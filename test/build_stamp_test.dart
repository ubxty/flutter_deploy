import 'dart:io';

import 'package:flutter_deploy/flutter_deploy.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('flutter_deploy_stamp_');
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  String stampPath([String name = 'build_info.dart']) =>
      p.join(tempDir.path, name);

  group('BuildStamper.ensureFile', () {
    test('creates file when it does not exist', () {
      final path = stampPath();
      final stamper = BuildStamper(filePath: path);
      expect(stamper.ensureFile(), isFalse);
      expect(File(path).existsSync(), isTrue);
      final content = File(path).readAsStringSync();
      expect(content, contains('class BuildInfo {'));
      expect(content, contains('static const String deployedAt'));
    });

    test('returns true when file is already valid', () {
      final path = stampPath();
      File(path).writeAsStringSync(
        'class BuildInfo {\n  static const String deployedAt = "";\n}\n',
      );
      expect(BuildStamper(filePath: path).ensureFile(), isTrue);
    });

    test('recreates file when class is missing', () {
      final path = stampPath();
      File(path).writeAsStringSync('// empty');
      final stamper = BuildStamper(filePath: path);
      expect(stamper.ensureFile(), isFalse);
      expect(File(path).readAsStringSync(), contains('class BuildInfo {'));
    });

    test('uses custom className and fieldName in generated file', () {
      final path = stampPath('deploy_info.dart');
      final stamper = BuildStamper(
        filePath: path,
        className: 'DeployInfo',
        fieldName: 'builtAt',
      );
      stamper.ensureFile();
      final content = File(path).readAsStringSync();
      expect(content, contains('class DeployInfo {'));
      expect(content, contains('static const String builtAt'));
    });
  });

  group('BuildStamper.stamp', () {
    test('writes timestamp to deployedAt field', () {
      final path = stampPath();
      final stamper = BuildStamper(filePath: path);
      final fixedTime = DateTime(2026, 4, 24, 15, 41);
      final ts = stamper.stamp(now: fixedTime);
      expect(ts, '240420261541');
      expect(File(path).readAsStringSync(), contains('"240420261541"'));
    });

    test('overwrites existing timestamp on second call', () {
      final path = stampPath();
      final stamper = BuildStamper(filePath: path);
      stamper.stamp(now: DateTime(2026, 1, 1, 0, 0));
      final ts2 = stamper.stamp(now: DateTime(2026, 4, 24, 15, 41));
      expect(ts2, '240420261541');
      final content = File(path).readAsStringSync();
      expect(content, contains('"240420261541"'));
      expect(content, isNot(contains('"010120260000"')));
    });

    test('uses custom className and fieldName', () {
      final path = stampPath('deploy_info.dart');
      final stamper = BuildStamper(
        filePath: path,
        className: 'DeployInfo',
        fieldName: 'builtAt',
      );
      stamper.stamp(now: DateTime(2026, 4, 24, 15, 41));
      final content = File(path).readAsStringSync();
      expect(content, contains('class DeployInfo {'));
      expect(content, contains('static const String builtAt = "240420261541"'));
    });
  });

  group('BuildStamper.formatTimestamp', () {
    test('formats datetime correctly', () {
      expect(
        BuildStamper.formatTimestamp(DateTime(2026, 4, 24, 15, 41)),
        '240420261541',
      );
    });

    test('zero-pads day and month', () {
      expect(
        BuildStamper.formatTimestamp(DateTime(2024, 1, 5, 9, 3)),
        '050120240903',
      );
    });

    test('handles midnight', () {
      expect(
        BuildStamper.formatTimestamp(DateTime(2025, 12, 31, 0, 0)),
        '311220250000',
      );
    });
  });
}
