import 'dart:io';

/// Copies and normalizes only the required assets from `last-resources-stable`
/// into `last-resources-migration/assets/`.
///
/// Explicitly excludes:
/// - `*.apk`, `*.zip`, `vault-graph.json`, `index.html`, `viewer.js`, `viewer.css`
/// - Duplicate `codex-items.json`
/// Normalizes directory/file names containing spaces or Unicode stars (`★`)
/// into safe ASCII snake_case paths for Android AAPT2, iOS Xcode, and Windows.
void main() {
  final migrationRoot = Directory.current;
  final stableRoot = Directory(
    '${migrationRoot.parent.path}${Platform.pathSeparator}last-resources-stable',
  );

  if (!stableRoot.existsSync()) {
    stderr.writeln('ERROR: Could not find last-resources-stable at ${stableRoot.path}');
    exit(1);
  }

  final targetAssets = Directory('${migrationRoot.path}/assets');
  if (targetAssets.existsSync()) {
    targetAssets.deleteSync(recursive: true);
  }
  targetAssets.createSync(recursive: true);

  int copiedFiles = 0;
  int copiedBytes = 0;

  void copyFile(File src, String relativeDest) {
    final dest = File('${targetAssets.path}/$relativeDest');
    dest.parent.createSync(recursive: true);
    src.copySync(dest.path);
    copiedFiles++;
    copiedBytes += src.lengthSync();
  }

  String normalizeSegment(String segment) {
    var s = segment.trim().toLowerCase();
    s = s.replaceAll('★', 't');
    s = s.replaceAll(RegExp(r'[^a-z0-9._-]+'), '_');
    s = s.replaceAll(RegExp(r'_+'), '_');
    s = s.replaceAll(RegExp(r'^_+|_+$'), '');
    return s;
  }

  void copyDirectory(Directory srcDir, String destPrefix, {bool normalizeNames = false}) {
    if (!srcDir.existsSync()) return;
    final baseLen = srcDir.path.length;
    for (final entity in srcDir.listSync(recursive: true)) {
      if (entity is! File) continue;
      final rel = entity.path
          .substring(baseLen + 1)
          .replaceAll('\\', '/');
      final lower = rel.toLowerCase();
      if (lower.endsWith('.apk') ||
          lower.endsWith('.zip') ||
          lower.endsWith('.html') ||
          lower.endsWith('.js') ||
          lower.endsWith('.css')) {
        continue;
      }

      String finalRel = rel;
      if (normalizeNames) {
        finalRel = rel.split('/').map(normalizeSegment).join('/');
      }
      copyFile(entity, '$destPrefix/$finalRel');
    }
  }

  // 1. Core sprites & icons
  copyDirectory(Directory('${stableRoot.path}/src/assets/icon'), 'icon');
  copyDirectory(Directory('${stableRoot.path}/src/assets/guilds'), 'guilds');
  copyDirectory(Directory('${stableRoot.path}/src/assets/materials'), 'materials');
  copyDirectory(
    Directory('${stableRoot.path}/src/assets/codex'),
    'codex',
    normalizeNames: true,
  );

  // 2. Single clean copy of structured data JSONs
  final dataFiles = <String, String>{
    '${stableRoot.path}/src/app/data/codex-items.json': 'data/codex-items.json',
    '${stableRoot.path}/src/app/data/item-subcategories.json': 'data/item-subcategories.json',
    '${stableRoot.path}/resources/material/translate.json': 'data/material-translate.json',
    '${stableRoot.path}/src/assets/map/markers.json': 'map/markers.json',
  };

  for (final entry in dataFiles.entries) {
    final f = File(entry.key);
    if (f.existsSync()) {
      copyFile(f, entry.value);
    } else {
      stdout.writeln('WARN: Missing optional file ${entry.key}');
    }
  }

  // 3. Map assets (normalized ASCII paths)
  copyDirectory(
    Directory('${stableRoot.path}/src/assets/map/proyects'),
    'map/proyects',
    normalizeNames: true,
  );

  final mb = (copiedBytes / (1024 * 1024)).toStringAsFixed(2);
  stdout.writeln('Synced $copiedFiles clean asset files ($mb MB) to ${targetAssets.path}');
}
