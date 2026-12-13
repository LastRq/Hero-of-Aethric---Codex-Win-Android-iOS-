// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CodexEntriesTable extends CodexEntries
    with TableInfo<$CodexEntriesTable, CodexEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CodexEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEsMeta = const VerificationMeta('nameEs');
  @override
  late final GeneratedColumn<String> nameEs = GeneratedColumn<String>(
    'name_es',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subcategoryMeta = const VerificationMeta(
    'subcategory',
  );
  @override
  late final GeneratedColumn<String> subcategory = GeneratedColumn<String>(
    'subcategory',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<int> tier = GeneratedColumn<int>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rarityMeta = const VerificationMeta('rarity');
  @override
  late final GeneratedColumn<String> rarity = GeneratedColumn<String>(
    'rarity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exoticMeta = const VerificationMeta('exotic');
  @override
  late final GeneratedColumn<bool> exotic = GeneratedColumn<bool>(
    'exotic',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("exotic" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _arisenMeta = const VerificationMeta('arisen');
  @override
  late final GeneratedColumn<bool> arisen = GeneratedColumn<bool>(
    'arisen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("arisen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _officialUrlMeta = const VerificationMeta(
    'officialUrl',
  );
  @override
  late final GeneratedColumn<String> officialUrl = GeneratedColumn<String>(
    'official_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawJsonMeta = const VerificationMeta(
    'rawJson',
  );
  @override
  late final GeneratedColumn<String> rawJson = GeneratedColumn<String>(
    'raw_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    nameEs,
    nameEn,
    category,
    subcategory,
    tier,
    icon,
    type,
    rarity,
    exotic,
    arisen,
    description,
    officialUrl,
    rawJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'codex_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CodexEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_es')) {
      context.handle(
        _nameEsMeta,
        nameEs.isAcceptableOrUnknown(data['name_es']!, _nameEsMeta),
      );
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('subcategory')) {
      context.handle(
        _subcategoryMeta,
        subcategory.isAcceptableOrUnknown(
          data['subcategory']!,
          _subcategoryMeta,
        ),
      );
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('rarity')) {
      context.handle(
        _rarityMeta,
        rarity.isAcceptableOrUnknown(data['rarity']!, _rarityMeta),
      );
    }
    if (data.containsKey('exotic')) {
      context.handle(
        _exoticMeta,
        exotic.isAcceptableOrUnknown(data['exotic']!, _exoticMeta),
      );
    }
    if (data.containsKey('arisen')) {
      context.handle(
        _arisenMeta,
        arisen.isAcceptableOrUnknown(data['arisen']!, _arisenMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('official_url')) {
      context.handle(
        _officialUrlMeta,
        officialUrl.isAcceptableOrUnknown(
          data['official_url']!,
          _officialUrlMeta,
        ),
      );
    }
    if (data.containsKey('raw_json')) {
      context.handle(
        _rawJsonMeta,
        rawJson.isAcceptableOrUnknown(data['raw_json']!, _rawJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_rawJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CodexEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CodexEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_es'],
      ),
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      subcategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategory'],
      ),
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tier'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      rarity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rarity'],
      ),
      exotic: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}exotic'],
      )!,
      arisen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}arisen'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      officialUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}official_url'],
      ),
      rawJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_json'],
      )!,
    );
  }

  @override
  $CodexEntriesTable createAlias(String alias) {
    return $CodexEntriesTable(attachedDatabase, alias);
  }
}

class CodexEntry extends DataClass implements Insertable<CodexEntry> {
  final String id;
  final String name;
  final String? nameEs;
  final String? nameEn;
  final String category;
  final String? subcategory;
  final int tier;
  final String icon;
  final String type;
  final String? rarity;
  final bool exotic;
  final bool arisen;
  final String? description;
  final String? officialUrl;
  final String rawJson;
  const CodexEntry({
    required this.id,
    required this.name,
    this.nameEs,
    this.nameEn,
    required this.category,
    this.subcategory,
    required this.tier,
    required this.icon,
    required this.type,
    this.rarity,
    required this.exotic,
    required this.arisen,
    this.description,
    this.officialUrl,
    required this.rawJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || nameEs != null) {
      map['name_es'] = Variable<String>(nameEs);
    }
    if (!nullToAbsent || nameEn != null) {
      map['name_en'] = Variable<String>(nameEn);
    }
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || subcategory != null) {
      map['subcategory'] = Variable<String>(subcategory);
    }
    map['tier'] = Variable<int>(tier);
    map['icon'] = Variable<String>(icon);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || rarity != null) {
      map['rarity'] = Variable<String>(rarity);
    }
    map['exotic'] = Variable<bool>(exotic);
    map['arisen'] = Variable<bool>(arisen);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || officialUrl != null) {
      map['official_url'] = Variable<String>(officialUrl);
    }
    map['raw_json'] = Variable<String>(rawJson);
    return map;
  }

  CodexEntriesCompanion toCompanion(bool nullToAbsent) {
    return CodexEntriesCompanion(
      id: Value(id),
      name: Value(name),
      nameEs: nameEs == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEs),
      nameEn: nameEn == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEn),
      category: Value(category),
      subcategory: subcategory == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategory),
      tier: Value(tier),
      icon: Value(icon),
      type: Value(type),
      rarity: rarity == null && nullToAbsent
          ? const Value.absent()
          : Value(rarity),
      exotic: Value(exotic),
      arisen: Value(arisen),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      officialUrl: officialUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(officialUrl),
      rawJson: Value(rawJson),
    );
  }

  factory CodexEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CodexEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      nameEs: serializer.fromJson<String?>(json['nameEs']),
      nameEn: serializer.fromJson<String?>(json['nameEn']),
      category: serializer.fromJson<String>(json['category']),
      subcategory: serializer.fromJson<String?>(json['subcategory']),
      tier: serializer.fromJson<int>(json['tier']),
      icon: serializer.fromJson<String>(json['icon']),
      type: serializer.fromJson<String>(json['type']),
      rarity: serializer.fromJson<String?>(json['rarity']),
      exotic: serializer.fromJson<bool>(json['exotic']),
      arisen: serializer.fromJson<bool>(json['arisen']),
      description: serializer.fromJson<String?>(json['description']),
      officialUrl: serializer.fromJson<String?>(json['officialUrl']),
      rawJson: serializer.fromJson<String>(json['rawJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'nameEs': serializer.toJson<String?>(nameEs),
      'nameEn': serializer.toJson<String?>(nameEn),
      'category': serializer.toJson<String>(category),
      'subcategory': serializer.toJson<String?>(subcategory),
      'tier': serializer.toJson<int>(tier),
      'icon': serializer.toJson<String>(icon),
      'type': serializer.toJson<String>(type),
      'rarity': serializer.toJson<String?>(rarity),
      'exotic': serializer.toJson<bool>(exotic),
      'arisen': serializer.toJson<bool>(arisen),
      'description': serializer.toJson<String?>(description),
      'officialUrl': serializer.toJson<String?>(officialUrl),
      'rawJson': serializer.toJson<String>(rawJson),
    };
  }

  CodexEntry copyWith({
    String? id,
    String? name,
    Value<String?> nameEs = const Value.absent(),
    Value<String?> nameEn = const Value.absent(),
    String? category,
    Value<String?> subcategory = const Value.absent(),
    int? tier,
    String? icon,
    String? type,
    Value<String?> rarity = const Value.absent(),
    bool? exotic,
    bool? arisen,
    Value<String?> description = const Value.absent(),
    Value<String?> officialUrl = const Value.absent(),
    String? rawJson,
  }) => CodexEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    nameEs: nameEs.present ? nameEs.value : this.nameEs,
    nameEn: nameEn.present ? nameEn.value : this.nameEn,
    category: category ?? this.category,
    subcategory: subcategory.present ? subcategory.value : this.subcategory,
    tier: tier ?? this.tier,
    icon: icon ?? this.icon,
    type: type ?? this.type,
    rarity: rarity.present ? rarity.value : this.rarity,
    exotic: exotic ?? this.exotic,
    arisen: arisen ?? this.arisen,
    description: description.present ? description.value : this.description,
    officialUrl: officialUrl.present ? officialUrl.value : this.officialUrl,
    rawJson: rawJson ?? this.rawJson,
  );
  CodexEntry copyWithCompanion(CodexEntriesCompanion data) {
    return CodexEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      nameEs: data.nameEs.present ? data.nameEs.value : this.nameEs,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      category: data.category.present ? data.category.value : this.category,
      subcategory: data.subcategory.present
          ? data.subcategory.value
          : this.subcategory,
      tier: data.tier.present ? data.tier.value : this.tier,
      icon: data.icon.present ? data.icon.value : this.icon,
      type: data.type.present ? data.type.value : this.type,
      rarity: data.rarity.present ? data.rarity.value : this.rarity,
      exotic: data.exotic.present ? data.exotic.value : this.exotic,
      arisen: data.arisen.present ? data.arisen.value : this.arisen,
      description: data.description.present
          ? data.description.value
          : this.description,
      officialUrl: data.officialUrl.present
          ? data.officialUrl.value
          : this.officialUrl,
      rawJson: data.rawJson.present ? data.rawJson.value : this.rawJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CodexEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameEs: $nameEs, ')
          ..write('nameEn: $nameEn, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('tier: $tier, ')
          ..write('icon: $icon, ')
          ..write('type: $type, ')
          ..write('rarity: $rarity, ')
          ..write('exotic: $exotic, ')
          ..write('arisen: $arisen, ')
          ..write('description: $description, ')
          ..write('officialUrl: $officialUrl, ')
          ..write('rawJson: $rawJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    nameEs,
    nameEn,
    category,
    subcategory,
    tier,
    icon,
    type,
    rarity,
    exotic,
    arisen,
    description,
    officialUrl,
    rawJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CodexEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.nameEs == this.nameEs &&
          other.nameEn == this.nameEn &&
          other.category == this.category &&
          other.subcategory == this.subcategory &&
          other.tier == this.tier &&
          other.icon == this.icon &&
          other.type == this.type &&
          other.rarity == this.rarity &&
          other.exotic == this.exotic &&
          other.arisen == this.arisen &&
          other.description == this.description &&
          other.officialUrl == this.officialUrl &&
          other.rawJson == this.rawJson);
}

class CodexEntriesCompanion extends UpdateCompanion<CodexEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> nameEs;
  final Value<String?> nameEn;
  final Value<String> category;
  final Value<String?> subcategory;
  final Value<int> tier;
  final Value<String> icon;
  final Value<String> type;
  final Value<String?> rarity;
  final Value<bool> exotic;
  final Value<bool> arisen;
  final Value<String?> description;
  final Value<String?> officialUrl;
  final Value<String> rawJson;
  final Value<int> rowid;
  const CodexEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.nameEs = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.category = const Value.absent(),
    this.subcategory = const Value.absent(),
    this.tier = const Value.absent(),
    this.icon = const Value.absent(),
    this.type = const Value.absent(),
    this.rarity = const Value.absent(),
    this.exotic = const Value.absent(),
    this.arisen = const Value.absent(),
    this.description = const Value.absent(),
    this.officialUrl = const Value.absent(),
    this.rawJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CodexEntriesCompanion.insert({
    required String id,
    required String name,
    this.nameEs = const Value.absent(),
    this.nameEn = const Value.absent(),
    required String category,
    this.subcategory = const Value.absent(),
    this.tier = const Value.absent(),
    this.icon = const Value.absent(),
    this.type = const Value.absent(),
    this.rarity = const Value.absent(),
    this.exotic = const Value.absent(),
    this.arisen = const Value.absent(),
    this.description = const Value.absent(),
    this.officialUrl = const Value.absent(),
    required String rawJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       category = Value(category),
       rawJson = Value(rawJson);
  static Insertable<CodexEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? nameEs,
    Expression<String>? nameEn,
    Expression<String>? category,
    Expression<String>? subcategory,
    Expression<int>? tier,
    Expression<String>? icon,
    Expression<String>? type,
    Expression<String>? rarity,
    Expression<bool>? exotic,
    Expression<bool>? arisen,
    Expression<String>? description,
    Expression<String>? officialUrl,
    Expression<String>? rawJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (nameEs != null) 'name_es': nameEs,
      if (nameEn != null) 'name_en': nameEn,
      if (category != null) 'category': category,
      if (subcategory != null) 'subcategory': subcategory,
      if (tier != null) 'tier': tier,
      if (icon != null) 'icon': icon,
      if (type != null) 'type': type,
      if (rarity != null) 'rarity': rarity,
      if (exotic != null) 'exotic': exotic,
      if (arisen != null) 'arisen': arisen,
      if (description != null) 'description': description,
      if (officialUrl != null) 'official_url': officialUrl,
      if (rawJson != null) 'raw_json': rawJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CodexEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? nameEs,
    Value<String?>? nameEn,
    Value<String>? category,
    Value<String?>? subcategory,
    Value<int>? tier,
    Value<String>? icon,
    Value<String>? type,
    Value<String?>? rarity,
    Value<bool>? exotic,
    Value<bool>? arisen,
    Value<String?>? description,
    Value<String?>? officialUrl,
    Value<String>? rawJson,
    Value<int>? rowid,
  }) {
    return CodexEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      nameEs: nameEs ?? this.nameEs,
      nameEn: nameEn ?? this.nameEn,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      tier: tier ?? this.tier,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      rarity: rarity ?? this.rarity,
      exotic: exotic ?? this.exotic,
      arisen: arisen ?? this.arisen,
      description: description ?? this.description,
      officialUrl: officialUrl ?? this.officialUrl,
      rawJson: rawJson ?? this.rawJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameEs.present) {
      map['name_es'] = Variable<String>(nameEs.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (subcategory.present) {
      map['subcategory'] = Variable<String>(subcategory.value);
    }
    if (tier.present) {
      map['tier'] = Variable<int>(tier.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (rarity.present) {
      map['rarity'] = Variable<String>(rarity.value);
    }
    if (exotic.present) {
      map['exotic'] = Variable<bool>(exotic.value);
    }
    if (arisen.present) {
      map['arisen'] = Variable<bool>(arisen.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (officialUrl.present) {
      map['official_url'] = Variable<String>(officialUrl.value);
    }
    if (rawJson.present) {
      map['raw_json'] = Variable<String>(rawJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CodexEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameEs: $nameEs, ')
          ..write('nameEn: $nameEn, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('tier: $tier, ')
          ..write('icon: $icon, ')
          ..write('type: $type, ')
          ..write('rarity: $rarity, ')
          ..write('exotic: $exotic, ')
          ..write('arisen: $arisen, ')
          ..write('description: $description, ')
          ..write('officialUrl: $officialUrl, ')
          ..write('rawJson: $rawJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CodexMetaTable extends CodexMeta
    with TableInfo<$CodexMetaTable, CodexMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CodexMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'codex_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<CodexMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CodexMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CodexMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $CodexMetaTable createAlias(String alias) {
    return $CodexMetaTable(attachedDatabase, alias);
  }
}

class CodexMetaData extends DataClass implements Insertable<CodexMetaData> {
  final String key;
  final String value;
  const CodexMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  CodexMetaCompanion toCompanion(bool nullToAbsent) {
    return CodexMetaCompanion(key: Value(key), value: Value(value));
  }

  factory CodexMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CodexMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  CodexMetaData copyWith({String? key, String? value}) =>
      CodexMetaData(key: key ?? this.key, value: value ?? this.value);
  CodexMetaData copyWithCompanion(CodexMetaCompanion data) {
    return CodexMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CodexMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CodexMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class CodexMetaCompanion extends UpdateCompanion<CodexMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const CodexMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CodexMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<CodexMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CodexMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return CodexMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CodexMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderRecordsTable extends ReminderRecords
    with TableInfo<$ReminderRecordsTable, ReminderRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemKeyMeta = const VerificationMeta(
    'itemKey',
  );
  @override
  late final GeneratedColumn<String> itemKey = GeneratedColumn<String>(
    'item_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetTimeMeta = const VerificationMeta(
    'targetTime',
  );
  @override
  late final GeneratedColumn<DateTime> targetTime = GeneratedColumn<DateTime>(
    'target_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guildMeta = const VerificationMeta('guild');
  @override
  late final GeneratedColumn<String> guild = GeneratedColumn<String>(
    'guild',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    itemKey,
    title,
    body,
    targetTime,
    guild,
    displayName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('item_key')) {
      context.handle(
        _itemKeyMeta,
        itemKey.isAcceptableOrUnknown(data['item_key']!, _itemKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_itemKeyMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('target_time')) {
      context.handle(
        _targetTimeMeta,
        targetTime.isAcceptableOrUnknown(data['target_time']!, _targetTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_targetTimeMeta);
    }
    if (data.containsKey('guild')) {
      context.handle(
        _guildMeta,
        guild.isAcceptableOrUnknown(data['guild']!, _guildMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      itemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_key'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      targetTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_time'],
      )!,
      guild: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guild'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
    );
  }

  @override
  $ReminderRecordsTable createAlias(String alias) {
    return $ReminderRecordsTable(attachedDatabase, alias);
  }
}

class ReminderRecord extends DataClass implements Insertable<ReminderRecord> {
  final int id;
  final String type;
  final String itemKey;
  final String title;
  final String body;
  final DateTime targetTime;
  final String? guild;
  final String? displayName;
  const ReminderRecord({
    required this.id,
    required this.type,
    required this.itemKey,
    required this.title,
    required this.body,
    required this.targetTime,
    this.guild,
    this.displayName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['item_key'] = Variable<String>(itemKey);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['target_time'] = Variable<DateTime>(targetTime);
    if (!nullToAbsent || guild != null) {
      map['guild'] = Variable<String>(guild);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    return map;
  }

  ReminderRecordsCompanion toCompanion(bool nullToAbsent) {
    return ReminderRecordsCompanion(
      id: Value(id),
      type: Value(type),
      itemKey: Value(itemKey),
      title: Value(title),
      body: Value(body),
      targetTime: Value(targetTime),
      guild: guild == null && nullToAbsent
          ? const Value.absent()
          : Value(guild),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
    );
  }

  factory ReminderRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRecord(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      itemKey: serializer.fromJson<String>(json['itemKey']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      targetTime: serializer.fromJson<DateTime>(json['targetTime']),
      guild: serializer.fromJson<String?>(json['guild']),
      displayName: serializer.fromJson<String?>(json['displayName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'itemKey': serializer.toJson<String>(itemKey),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'targetTime': serializer.toJson<DateTime>(targetTime),
      'guild': serializer.toJson<String?>(guild),
      'displayName': serializer.toJson<String?>(displayName),
    };
  }

  ReminderRecord copyWith({
    int? id,
    String? type,
    String? itemKey,
    String? title,
    String? body,
    DateTime? targetTime,
    Value<String?> guild = const Value.absent(),
    Value<String?> displayName = const Value.absent(),
  }) => ReminderRecord(
    id: id ?? this.id,
    type: type ?? this.type,
    itemKey: itemKey ?? this.itemKey,
    title: title ?? this.title,
    body: body ?? this.body,
    targetTime: targetTime ?? this.targetTime,
    guild: guild.present ? guild.value : this.guild,
    displayName: displayName.present ? displayName.value : this.displayName,
  );
  ReminderRecord copyWithCompanion(ReminderRecordsCompanion data) {
    return ReminderRecord(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      itemKey: data.itemKey.present ? data.itemKey.value : this.itemKey,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      targetTime: data.targetTime.present
          ? data.targetTime.value
          : this.targetTime,
      guild: data.guild.present ? data.guild.value : this.guild,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRecord(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('itemKey: $itemKey, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('targetTime: $targetTime, ')
          ..write('guild: $guild, ')
          ..write('displayName: $displayName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    itemKey,
    title,
    body,
    targetTime,
    guild,
    displayName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRecord &&
          other.id == this.id &&
          other.type == this.type &&
          other.itemKey == this.itemKey &&
          other.title == this.title &&
          other.body == this.body &&
          other.targetTime == this.targetTime &&
          other.guild == this.guild &&
          other.displayName == this.displayName);
}

class ReminderRecordsCompanion extends UpdateCompanion<ReminderRecord> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> itemKey;
  final Value<String> title;
  final Value<String> body;
  final Value<DateTime> targetTime;
  final Value<String?> guild;
  final Value<String?> displayName;
  const ReminderRecordsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.itemKey = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.targetTime = const Value.absent(),
    this.guild = const Value.absent(),
    this.displayName = const Value.absent(),
  });
  ReminderRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String itemKey,
    required String title,
    required String body,
    required DateTime targetTime,
    this.guild = const Value.absent(),
    this.displayName = const Value.absent(),
  }) : type = Value(type),
       itemKey = Value(itemKey),
       title = Value(title),
       body = Value(body),
       targetTime = Value(targetTime);
  static Insertable<ReminderRecord> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? itemKey,
    Expression<String>? title,
    Expression<String>? body,
    Expression<DateTime>? targetTime,
    Expression<String>? guild,
    Expression<String>? displayName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (itemKey != null) 'item_key': itemKey,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (targetTime != null) 'target_time': targetTime,
      if (guild != null) 'guild': guild,
      if (displayName != null) 'display_name': displayName,
    });
  }

  ReminderRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? itemKey,
    Value<String>? title,
    Value<String>? body,
    Value<DateTime>? targetTime,
    Value<String?>? guild,
    Value<String?>? displayName,
  }) {
    return ReminderRecordsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      itemKey: itemKey ?? this.itemKey,
      title: title ?? this.title,
      body: body ?? this.body,
      targetTime: targetTime ?? this.targetTime,
      guild: guild ?? this.guild,
      displayName: displayName ?? this.displayName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (itemKey.present) {
      map['item_key'] = Variable<String>(itemKey.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (targetTime.present) {
      map['target_time'] = Variable<DateTime>(targetTime.value);
    }
    if (guild.present) {
      map['guild'] = Variable<String>(guild.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRecordsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('itemKey: $itemKey, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('targetTime: $targetTime, ')
          ..write('guild: $guild, ')
          ..write('displayName: $displayName')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CodexEntriesTable codexEntries = $CodexEntriesTable(this);
  late final $CodexMetaTable codexMeta = $CodexMetaTable(this);
  late final $ReminderRecordsTable reminderRecords = $ReminderRecordsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    codexEntries,
    codexMeta,
    reminderRecords,
  ];
}

typedef $$CodexEntriesTableCreateCompanionBuilder =
    CodexEntriesCompanion Function({
      required String id,
      required String name,
      Value<String?> nameEs,
      Value<String?> nameEn,
      required String category,
      Value<String?> subcategory,
      Value<int> tier,
      Value<String> icon,
      Value<String> type,
      Value<String?> rarity,
      Value<bool> exotic,
      Value<bool> arisen,
      Value<String?> description,
      Value<String?> officialUrl,
      required String rawJson,
      Value<int> rowid,
    });
typedef $$CodexEntriesTableUpdateCompanionBuilder =
    CodexEntriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> nameEs,
      Value<String?> nameEn,
      Value<String> category,
      Value<String?> subcategory,
      Value<int> tier,
      Value<String> icon,
      Value<String> type,
      Value<String?> rarity,
      Value<bool> exotic,
      Value<bool> arisen,
      Value<String?> description,
      Value<String?> officialUrl,
      Value<String> rawJson,
      Value<int> rowid,
    });

class $$CodexEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CodexEntriesTable> {
  $$CodexEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEs => $composableBuilder(
    column: $table.nameEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get exotic => $composableBuilder(
    column: $table.exotic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get arisen => $composableBuilder(
    column: $table.arisen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get officialUrl => $composableBuilder(
    column: $table.officialUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CodexEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CodexEntriesTable> {
  $$CodexEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEs => $composableBuilder(
    column: $table.nameEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get exotic => $composableBuilder(
    column: $table.exotic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get arisen => $composableBuilder(
    column: $table.arisen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get officialUrl => $composableBuilder(
    column: $table.officialUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CodexEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CodexEntriesTable> {
  $$CodexEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameEs =>
      $composableBuilder(column: $table.nameEs, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get rarity =>
      $composableBuilder(column: $table.rarity, builder: (column) => column);

  GeneratedColumn<bool> get exotic =>
      $composableBuilder(column: $table.exotic, builder: (column) => column);

  GeneratedColumn<bool> get arisen =>
      $composableBuilder(column: $table.arisen, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get officialUrl => $composableBuilder(
    column: $table.officialUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawJson =>
      $composableBuilder(column: $table.rawJson, builder: (column) => column);
}

class $$CodexEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CodexEntriesTable,
          CodexEntry,
          $$CodexEntriesTableFilterComposer,
          $$CodexEntriesTableOrderingComposer,
          $$CodexEntriesTableAnnotationComposer,
          $$CodexEntriesTableCreateCompanionBuilder,
          $$CodexEntriesTableUpdateCompanionBuilder,
          (
            CodexEntry,
            BaseReferences<_$AppDatabase, $CodexEntriesTable, CodexEntry>,
          ),
          CodexEntry,
          PrefetchHooks Function()
        > {
  $$CodexEntriesTableTableManager(_$AppDatabase db, $CodexEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CodexEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CodexEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CodexEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> nameEs = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> subcategory = const Value.absent(),
                Value<int> tier = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> rarity = const Value.absent(),
                Value<bool> exotic = const Value.absent(),
                Value<bool> arisen = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> officialUrl = const Value.absent(),
                Value<String> rawJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CodexEntriesCompanion(
                id: id,
                name: name,
                nameEs: nameEs,
                nameEn: nameEn,
                category: category,
                subcategory: subcategory,
                tier: tier,
                icon: icon,
                type: type,
                rarity: rarity,
                exotic: exotic,
                arisen: arisen,
                description: description,
                officialUrl: officialUrl,
                rawJson: rawJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> nameEs = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                required String category,
                Value<String?> subcategory = const Value.absent(),
                Value<int> tier = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> rarity = const Value.absent(),
                Value<bool> exotic = const Value.absent(),
                Value<bool> arisen = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> officialUrl = const Value.absent(),
                required String rawJson,
                Value<int> rowid = const Value.absent(),
              }) => CodexEntriesCompanion.insert(
                id: id,
                name: name,
                nameEs: nameEs,
                nameEn: nameEn,
                category: category,
                subcategory: subcategory,
                tier: tier,
                icon: icon,
                type: type,
                rarity: rarity,
                exotic: exotic,
                arisen: arisen,
                description: description,
                officialUrl: officialUrl,
                rawJson: rawJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CodexEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CodexEntriesTable,
      CodexEntry,
      $$CodexEntriesTableFilterComposer,
      $$CodexEntriesTableOrderingComposer,
      $$CodexEntriesTableAnnotationComposer,
      $$CodexEntriesTableCreateCompanionBuilder,
      $$CodexEntriesTableUpdateCompanionBuilder,
      (
        CodexEntry,
        BaseReferences<_$AppDatabase, $CodexEntriesTable, CodexEntry>,
      ),
      CodexEntry,
      PrefetchHooks Function()
    >;
typedef $$CodexMetaTableCreateCompanionBuilder =
    CodexMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$CodexMetaTableUpdateCompanionBuilder =
    CodexMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$CodexMetaTableFilterComposer
    extends Composer<_$AppDatabase, $CodexMetaTable> {
  $$CodexMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CodexMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $CodexMetaTable> {
  $$CodexMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CodexMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $CodexMetaTable> {
  $$CodexMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$CodexMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CodexMetaTable,
          CodexMetaData,
          $$CodexMetaTableFilterComposer,
          $$CodexMetaTableOrderingComposer,
          $$CodexMetaTableAnnotationComposer,
          $$CodexMetaTableCreateCompanionBuilder,
          $$CodexMetaTableUpdateCompanionBuilder,
          (
            CodexMetaData,
            BaseReferences<_$AppDatabase, $CodexMetaTable, CodexMetaData>,
          ),
          CodexMetaData,
          PrefetchHooks Function()
        > {
  $$CodexMetaTableTableManager(_$AppDatabase db, $CodexMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CodexMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CodexMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CodexMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CodexMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => CodexMetaCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CodexMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CodexMetaTable,
      CodexMetaData,
      $$CodexMetaTableFilterComposer,
      $$CodexMetaTableOrderingComposer,
      $$CodexMetaTableAnnotationComposer,
      $$CodexMetaTableCreateCompanionBuilder,
      $$CodexMetaTableUpdateCompanionBuilder,
      (
        CodexMetaData,
        BaseReferences<_$AppDatabase, $CodexMetaTable, CodexMetaData>,
      ),
      CodexMetaData,
      PrefetchHooks Function()
    >;
typedef $$ReminderRecordsTableCreateCompanionBuilder =
    ReminderRecordsCompanion Function({
      Value<int> id,
      required String type,
      required String itemKey,
      required String title,
      required String body,
      required DateTime targetTime,
      Value<String?> guild,
      Value<String?> displayName,
    });
typedef $$ReminderRecordsTableUpdateCompanionBuilder =
    ReminderRecordsCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<String> itemKey,
      Value<String> title,
      Value<String> body,
      Value<DateTime> targetTime,
      Value<String?> guild,
      Value<String?> displayName,
    });

class $$ReminderRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderRecordsTable> {
  $$ReminderRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemKey => $composableBuilder(
    column: $table.itemKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetTime => $composableBuilder(
    column: $table.targetTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get guild => $composableBuilder(
    column: $table.guild,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReminderRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderRecordsTable> {
  $$ReminderRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemKey => $composableBuilder(
    column: $table.itemKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetTime => $composableBuilder(
    column: $table.targetTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guild => $composableBuilder(
    column: $table.guild,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReminderRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderRecordsTable> {
  $$ReminderRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get itemKey =>
      $composableBuilder(column: $table.itemKey, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get targetTime => $composableBuilder(
    column: $table.targetTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get guild =>
      $composableBuilder(column: $table.guild, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );
}

class $$ReminderRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminderRecordsTable,
          ReminderRecord,
          $$ReminderRecordsTableFilterComposer,
          $$ReminderRecordsTableOrderingComposer,
          $$ReminderRecordsTableAnnotationComposer,
          $$ReminderRecordsTableCreateCompanionBuilder,
          $$ReminderRecordsTableUpdateCompanionBuilder,
          (
            ReminderRecord,
            BaseReferences<
              _$AppDatabase,
              $ReminderRecordsTable,
              ReminderRecord
            >,
          ),
          ReminderRecord,
          PrefetchHooks Function()
        > {
  $$ReminderRecordsTableTableManager(
    _$AppDatabase db,
    $ReminderRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> itemKey = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> targetTime = const Value.absent(),
                Value<String?> guild = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
              }) => ReminderRecordsCompanion(
                id: id,
                type: type,
                itemKey: itemKey,
                title: title,
                body: body,
                targetTime: targetTime,
                guild: guild,
                displayName: displayName,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String itemKey,
                required String title,
                required String body,
                required DateTime targetTime,
                Value<String?> guild = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
              }) => ReminderRecordsCompanion.insert(
                id: id,
                type: type,
                itemKey: itemKey,
                title: title,
                body: body,
                targetTime: targetTime,
                guild: guild,
                displayName: displayName,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReminderRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminderRecordsTable,
      ReminderRecord,
      $$ReminderRecordsTableFilterComposer,
      $$ReminderRecordsTableOrderingComposer,
      $$ReminderRecordsTableAnnotationComposer,
      $$ReminderRecordsTableCreateCompanionBuilder,
      $$ReminderRecordsTableUpdateCompanionBuilder,
      (
        ReminderRecord,
        BaseReferences<_$AppDatabase, $ReminderRecordsTable, ReminderRecord>,
      ),
      ReminderRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CodexEntriesTableTableManager get codexEntries =>
      $$CodexEntriesTableTableManager(_db, _db.codexEntries);
  $$CodexMetaTableTableManager get codexMeta =>
      $$CodexMetaTableTableManager(_db, _db.codexMeta);
  $$ReminderRecordsTableTableManager get reminderRecords =>
      $$ReminderRecordsTableTableManager(_db, _db.reminderRecords);
}
