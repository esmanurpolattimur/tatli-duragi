import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Stage 8 acceptance: "Projede referans oyuna ait dosya, isim veya metin yok".
/// The names are stored reversed so this check does not carry them itself.
void main() {
  const reversed = ['yab elknirps', 'yabelknirps', 'etyb ragus', 'etybragus'];
  final banned = [for (final n in reversed) n.split('').reversed.join()];

  test('no file in the project names the reference game or its studio', () {
    final hits = <String>[];
    for (final root in ['lib', 'assets', 'web', 'test', 'android/app/src', 'README.md', 'pubspec.yaml']) {
      final e = FileSystemEntity.typeSync(root);
      final files = e == FileSystemEntityType.directory
          ? Directory(root).listSync(recursive: true).whereType<File>()
          : e == FileSystemEntityType.file
              ? [File(root)]
              : const <File>[];
      for (final f in files) {
        final name = f.path.toLowerCase();
        if (banned.any((b) => name.contains(b.replaceAll(' ', '')) || name.contains(b))) hits.add(f.path);
        if (name.endsWith('.png') || name.endsWith('.wav') || name.endsWith('.ico')) continue;
        String text;
        try {
          text = f.readAsStringSync().toLowerCase();
        } catch (_) {
          continue; // binary
        }
        for (final b in banned) {
          if (text.contains(b)) hits.add('${f.path}: $b');
        }
      }
    }
    expect(hits, isEmpty);
  });

  test('the web build and the Android app carry the game\'s own name', () {
    expect(File('web/index.html').readAsStringSync(), contains('<title>Tatlı Durağı</title>'));
    expect(File('web/manifest.json').readAsStringSync(), contains('"name": "Tatlı Durağı"'));
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(), contains('android:label="Tatlı Durağı"'));
  });

  test('release signing reads key.properties, and secrets stay out of git', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('key.properties'));
    expect(gradle, contains('signingConfigs.getByName("release")'));
    final ignore = File('android/.gitignore').readAsStringSync();
    expect(ignore, contains('key.properties'));
    expect(ignore, contains('**/*.jks'));
  });
}
