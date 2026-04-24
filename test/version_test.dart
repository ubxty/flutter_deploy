import 'package:flutter_deploy/flutter_deploy.dart';
import 'package:test/test.dart';

void main() {
  group('FlutterVersion', () {
    group('parse', () {
      test('parses semver+build', () {
        final v = FlutterVersion.parse('1.2.3+45');
        expect(v.major, 1);
        expect(v.minor, 2);
        expect(v.patch, 3);
        expect(v.build, 45);
      });

      test('parses plain semver (no build number)', () {
        final v = FlutterVersion.parse('2.0.0');
        expect(v.major, 2);
        expect(v.minor, 0);
        expect(v.patch, 0);
        expect(v.build, 0);
      });

      test('parses zero build number', () {
        expect(FlutterVersion.parse('1.0.0+0').build, 0);
      });

      test('parses large build numbers', () {
        expect(FlutterVersion.parse('10.20.30+999').build, 999);
      });
    });

    group('withIncrementedBuild', () {
      test('increments build by exactly 1', () {
        final v = FlutterVersion.parse('1.0.0+79').withIncrementedBuild();
        expect(v.build, 80);
        expect(v.toString(), '1.0.0+80');
      });

      test('does not change the version name', () {
        final v = FlutterVersion.parse('2.3.4+99').withIncrementedBuild();
        expect(v.versionName, '2.3.4');
      });
    });

    group('withBuild', () {
      test('sets build to the given value', () {
        final v = FlutterVersion.parse('1.0.0+1').withBuild(50);
        expect(v.build, 50);
        expect(v.versionName, '1.0.0');
      });
    });

    group('versionName', () {
      test('returns major.minor.patch', () {
        expect(FlutterVersion.parse('1.2.3+45').versionName, '1.2.3');
      });
    });

    group('buildString', () {
      test('returns build as a string', () {
        expect(FlutterVersion.parse('1.0.0+79').buildString, '79');
      });
    });

    group('toString', () {
      test('produces correct output', () {
        final v = FlutterVersion(major: 1, minor: 2, patch: 3, build: 45);
        expect(v.toString(), '1.2.3+45');
      });
    });

    group('isValid', () {
      test('accepts semver+build', () {
        expect(FlutterVersion.isValid('1.0.0+1'), isTrue);
        expect(FlutterVersion.isValid('10.20.30+999'), isTrue);
      });

      test('accepts plain semver', () {
        expect(FlutterVersion.isValid('1.0.0'), isTrue);
      });

      test('rejects empty string', () {
        expect(FlutterVersion.isValid(''), isFalse);
      });

      test('rejects two-part version', () {
        expect(FlutterVersion.isValid('1.0'), isFalse);
      });

      test('rejects v-prefix', () {
        expect(FlutterVersion.isValid('v1.0.0+1'), isFalse);
      });

      test('rejects pre-release suffix', () {
        expect(FlutterVersion.isValid('1.0.0-beta'), isFalse);
      });
    });
  });
}
