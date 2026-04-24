import 'dart:io';

import 'package:flutter_deploy/flutter_deploy.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('flutter_deploy_pubspec_');
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  String pubspecPath() => p.join(tempDir.path, 'pubspec.yaml');

  void write(String content) => File(pubspecPath()).writeAsStringSync(content);

  group('PubspecManager.readVersion', () {
    test('reads a standard version', () {
      write('name: app\nversion: 1.0.0+79\n');
      final v = PubspecManager(path: pubspecPath()).readVersion();
      expect(v, isNotNull);
      expect(v!.build, 79);
      expect(v.versionName, '1.0.0');
    });

    test('reads version without build number', () {
      write('name: app\nversion: 2.1.0\n');
      final v = PubspecManager(path: pubspecPath()).readVersion();
      expect(v?.versionName, '2.1.0');
      expect(v?.build, 0);
    });

    test('returns null when file does not exist', () {
      final v =
          PubspecManager(path: p.join(tempDir.path, 'missing.yaml'))
              .readVersion();
      expect(v, isNull);
    });

    test('returns null when version line is absent', () {
      write('name: app\n');
      final v = PubspecManager(path: pubspecPath()).readVersion();
      expect(v, isNull);
    });
  });

  group('PubspecManager.writeVersion', () {
    test('updates the version line', () {
      write('name: app\nversion: 1.0.0+79\n');
      final manager = PubspecManager(path: pubspecPath());
      final result = manager.writeVersion(FlutterVersion.parse('1.0.0+80'));
      expect(result, isTrue);
      final content = File(pubspecPath()).readAsStringSync();
      expect(content, contains('version: 1.0.0+80'));
      expect(content, isNot(contains('version: 1.0.0+79')));
    });

    test('preserves surrounding content', () {
      write('name: app\nversion: 1.0.0+1\ndescription: hello\n');
      PubspecManager(path: pubspecPath())
          .writeVersion(FlutterVersion.parse('1.0.0+2'));
      final content = File(pubspecPath()).readAsStringSync();
      expect(content, contains('name: app'));
      expect(content, contains('description: hello'));
      expect(content, contains('version: 1.0.0+2'));
    });

    test('returns false when file does not exist', () {
      final result =
          PubspecManager(path: p.join(tempDir.path, 'missing.yaml'))
              .writeVersion(FlutterVersion.parse('1.0.0+1'));
      expect(result, isFalse);
    });

    test('returns false when version is already identical', () {
      write('name: app\nversion: 1.0.0+1\n');
      final result = PubspecManager(path: pubspecPath())
          .writeVersion(FlutterVersion.parse('1.0.0+1'));
      expect(result, isFalse);
    });
  });
}
