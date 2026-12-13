import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class CodexEntries extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get nameEs => text().nullable()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get category => text()();
  TextColumn get subcategory => text().nullable()();
  IntColumn get tier => integer().withDefault(const Constant(1))();
  TextColumn get icon => text().withDefault(const Constant(''))();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get rarity => text().nullable()();
  BoolColumn get exotic => boolean().withDefault(const Constant(false))();
  BoolColumn get arisen => boolean().withDefault(const Constant(false))();
  TextColumn get description => text().nullable()();
  TextColumn get officialUrl => text().nullable()();
  TextColumn get rawJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CodexMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class ReminderRecords extends Table {
  IntColumn get id => integer()();
  TextColumn get type => text()(); // 'material' | 'tower50' | 'custom_floor'
  TextColumn get itemKey => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  DateTimeColumn get targetTime => dateTime()();
  TextColumn get guild => text().nullable()();
  TextColumn get displayName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [CodexEntries, CodexMeta, ReminderRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _ensureFtsTable();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await _ensureFtsTable();
            await _rebuildFtsIndex();
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'last_resources_native_db');
  }

  Future<void> _ensureFtsTable() async {
    await customStatement(
      'CREATE VIRTUAL TABLE IF NOT EXISTS codex_fts USING fts5('
      'id UNINDEXED, name, name_es, name_en, subcategory, type'
      ')',
    );
  }

  Future<void> _rebuildFtsIndex() async {
    await _ensureFtsTable();
    await customStatement('DELETE FROM codex_fts');
    await customStatement(
      'INSERT INTO codex_fts(id, name, name_es, name_en, subcategory, type) '
      'SELECT id, name, COALESCE(name_es, \'\'), COALESCE(name_en, \'\'), '
      'COALESCE(subcategory, \'\'), COALESCE(type, \'\') FROM codex_entries',
    );
  }

  Future<int> countCodexEntries() async {
    final countExp = codexEntries.id.count();
    final query = selectOnly(codexEntries)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<List<CodexEntry>> getAllEntries() => select(codexEntries).get();

  Future<List<CodexEntry>> getEntriesByCategory(String category) {
    return (select(codexEntries)..where((t) => t.category.equals(category))).get();
  }

  Future<List<String>> getSubcategories(String category) async {
    final rows = category == 'all'
        ? await customSelect(
            'SELECT DISTINCT subcategory FROM codex_entries '
            'WHERE subcategory IS NOT NULL AND subcategory != \'\' '
            'ORDER BY subcategory ASC',
          ).get()
        : await customSelect(
            'SELECT DISTINCT subcategory FROM codex_entries '
            'WHERE category = ? AND subcategory IS NOT NULL AND subcategory != \'\' '
            'ORDER BY subcategory ASC',
            variables: [Variable.withString(category)],
          ).get();
    return rows.map((r) => r.read<String>('subcategory')).toList();
  }

  Future<CodexEntry?> findEntryByNameOrId(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return null;
    final lower = clean.toLowerCase();

    final exact = await (select(codexEntries)
          ..where(
            (t) =>
                t.id.equals(clean) |
                t.name.lower().equals(lower) |
                t.nameEs.lower().equals(lower) |
                t.nameEn.lower().equals(lower),
          )
          ..limit(1))
        .getSingleOrNull();
    if (exact != null) return exact;

    final partial = await searchCodex(query: clean, limit: 1);
    return partial.isNotEmpty ? partial.first : null;
  }

  String _toFtsQuery(String raw) {
    final tokens = raw
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9áéíóúñüÁÉÍÓÚÑÜ\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .map((t) => '"$t"*')
        .toList();
    return tokens.join(' AND ');
  }

  Future<List<CodexEntry>> searchCodex({
    String query = '',
    String category = 'all',
    String subcategory = 'all',
    int? tier,
    int limit = 100,
    int offset = 0,
  }) async {
    final q = query.trim();
    if (q.isNotEmpty) {
      final ftsExpr = _toFtsQuery(q);
      if (ftsExpr.isNotEmpty) {
        try {
          final whereClauses = <String>['codex_fts MATCH ?'];
          final vars = <Variable<Object>>[Variable.withString(ftsExpr)];

          if (category != 'all') {
            whereClauses.add('e.category = ?');
            vars.add(Variable.withString(category));
          }
          if (subcategory != 'all') {
            whereClauses.add('e.subcategory = ?');
            vars.add(Variable.withString(subcategory));
          }
          if (tier != null) {
            whereClauses.add('e.tier = ?');
            vars.add(Variable.withInt(tier));
          }
          vars.add(Variable.withInt(limit));
          vars.add(Variable.withInt(offset));

          final rows = await customSelect(
            'SELECT e.* FROM codex_entries e '
            'INNER JOIN codex_fts ON e.id = codex_fts.id '
            'WHERE ${whereClauses.join(' AND ')} '
            'ORDER BY e.tier ASC, e.name ASC '
            'LIMIT ? OFFSET ?',
            variables: vars,
            readsFrom: {codexEntries},
          ).get();

          return rows.map((r) => codexEntries.map(r.data)).toList();
        } catch (_) {
          // Fallback to LIKE if FTS5 query fails on special characters
        }
      }
    }

    final stmt = select(codexEntries);
    if (category != 'all') {
      stmt.where((t) => t.category.equals(category));
    }
    if (subcategory != 'all') {
      stmt.where((t) => t.subcategory.equals(subcategory));
    }
    if (tier != null) {
      stmt.where((t) => t.tier.equals(tier));
    }
    if (q.isNotEmpty) {
      final like = '%$q%';
      stmt.where(
        (t) =>
            t.name.like(like) |
            t.nameEs.like(like) |
            t.nameEn.like(like) |
            t.subcategory.like(like),
      );
    }
    stmt
      ..orderBy([(t) => OrderingTerm.asc(t.tier), (t) => OrderingTerm.asc(t.name)])
      ..limit(limit, offset: offset);
    return stmt.get();
  }

  Future<void> replaceAllCodexEntries(
    List<CodexEntriesCompanion> rows, {
    required String lastSyncIso,
    required bool isCustom,
  }) async {
    await transaction(() async {
      await delete(codexEntries).go();
      await batch((b) {
        b.insertAllOnConflictUpdate(codexEntries, rows);
      });
      await into(codexMeta).insertOnConflictUpdate(
        CodexMetaCompanion.insert(key: 'lastSync', value: lastSyncIso),
      );
      await into(codexMeta).insertOnConflictUpdate(
        CodexMetaCompanion.insert(key: 'isCustom', value: isCustom ? '1' : '0'),
      );
      await _rebuildFtsIndex();
    });
  }

  Future<String?> getMetaValue(String key) async {
    final row = await (select(codexMeta)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }
}
