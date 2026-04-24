import 'dart:io';

import 'package:flutter_deploy/flutter_deploy.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('flutter_deploy_ios_');
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  IosSync makeSync({String? plist, String? pbx}) => IosSync(
        plistPath: plist ?? p.join(tempDir.path, 'Info.plist'),
        pbxprojPath: pbx ?? p.join(tempDir.path, 'project.pbxproj'),
      );

  group('IosSync.plistExists', () {
    test('returns false when plist is absent', () {
      expect(makeSync().plistExists, isFalse);
    });

    test('returns true when plist exists', () {
      final f = File(p.join(tempDir.path, 'Info.plist'))
        ..writeAsStringSync('<plist/>');
      expect(makeSync(plist: f.path).plistExists, isTrue);
    });
  });

  group('IosSync.updatePbxproj', () {
    String pbxContent({String build = '79', String version = '1.0.0'}) =>
        'CURRENT_PROJECT_VERSION = $build;\nMARKETING_VERSION = $version;\n';

    test('updates CURRENT_PROJECT_VERSION', () {
      final pbx = File(p.join(tempDir.path, 'project.pbxproj'))
        ..writeAsStringSync(pbxContent());
      expect(makeSync(pbx: pbx.path).updatePbxproj('1.0.0', '80'), isTrue);
      expect(pbx.readAsStringSync(), contains('CURRENT_PROJECT_VERSION = 80;'));
    });

    test('updates MARKETING_VERSION', () {
      final pbx = File(p.join(tempDir.path, 'project.pbxproj'))
        ..writeAsStringSync(pbxContent());
      makeSync(pbx: pbx.path).updatePbxproj('2.0.0', '80');
      expect(pbx.readAsStringSync(), contains('MARKETING_VERSION = 2.0.0;'));
    });

    test('does not change unrelated content', () {
      final pbx = File(p.join(tempDir.path, 'project.pbxproj'))
        ..writeAsStringSync('PRODUCT_NAME = MyApp;\n${pbxContent()}');
      makeSync(pbx: pbx.path).updatePbxproj('1.0.0', '80');
      expect(pbx.readAsStringSync(), contains('PRODUCT_NAME = MyApp;'));
    });

    test('returns false when file does not exist', () {
      expect(makeSync().updatePbxproj('1.0.0', '80'), isFalse);
    });

    test('replaces all occurrences (Xcode has two per config)', () {
      final content = '${pbxContent()}${pbxContent()}';
      final pbx = File(p.join(tempDir.path, 'project.pbxproj'))
        ..writeAsStringSync(content);
      makeSync(pbx: pbx.path).updatePbxproj('1.0.0', '80');
      final updated = pbx.readAsStringSync();
      expect(
        'CURRENT_PROJECT_VERSION = 80;'.allMatches(updated).length,
        2,
      );
    });
  });

  group('IosSync.updatePlist', () {
    test('returns false when PlistBuddy is unavailable or plist is missing', () {
      // PlistBuddy is macOS-only. On Linux/Windows this always returns false.
      // On macOS it also returns false here because plistPath does not exist.
      final result = makeSync().updatePlist('1.0.0', '80');
      expect(result, isFalse);
    });
  });
}
