import 'dart:io';

import 'build_stamp.dart';
import 'ios_sync.dart';
import 'platform_utils.dart';
import 'pubspec_manager.dart';
import 'version.dart';

/// Orchestrates the full deploy workflow.
///
/// Supports **interactive** mode (prompts with smart defaults) and
/// **non-interactive / CI** mode (driven entirely by constructor parameters).
///
/// Example — non-interactive bump:
/// ```dart
/// await DeployRunner(autoBump: true).run();
/// ```
class DeployRunner {
  /// When `true`, no files are written and no commands are executed.
  final bool dryRun;

  /// When set, this exact version string is used instead of prompting.
  final String? versionOverride;

  /// When `true`, the build number is auto-incremented without prompting.
  final bool autoBump;

  /// When set, this Dart file is stamped with a build timestamp.
  final String? stampFilePath;

  /// When `true`, build timestamp stamping is skipped entirely.
  final bool skipStamp;

  /// When non-null, overrides iOS project-file sync auto-detection.
  /// `true` = always sync, `false` = never sync, `null` = auto-detect.
  final bool? syncIos;

  const DeployRunner({
    this.dryRun = false,
    this.versionOverride,
    this.autoBump = false,
    this.stampFilePath,
    this.skipStamp = false,
    this.syncIos,
  });

  bool get _isInteractive => !autoBump && versionOverride == null;

  Future<void> run() async {
    _banner();

    // ── Optional stamp ────────────────────────────────────────────────────────
    if (!skipStamp) {
      String? path = stampFilePath;
      if (path == null && _isInteractive) {
        if (_promptYn('Stamp a build-info Dart file?', defaultYes: false)) {
          stdout.write('File path [lib/build_info.dart]: ');
          final raw = stdin.readLineSync()?.trim() ?? '';
          path = raw.isEmpty ? 'lib/build_info.dart' : raw;
        }
      }
      if (path != null) _doStamp(path);
    }

    // ── Version update ────────────────────────────────────────────────────────
    await _doVersionUpdate();
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  void _doStamp(String filePath) {
    if (dryRun) {
      final ts = BuildStamper.formatTimestamp(DateTime.now());
      print('🔍 [dry-run] Would stamp "$filePath" → deployedAt = "$ts"');
      return;
    }
    final ts = BuildStamper(filePath: filePath).stamp();
    print('📅 Stamped "$filePath" → deployedAt = "$ts"');
  }

  Future<void> _doVersionUpdate() async {
    final manager = PubspecManager();
    final current = manager.readVersion();
    if (current == null) {
      print(
        '❌ Could not read version from pubspec.yaml. '
        'Run this tool from the Flutter project root.',
      );
      return;
    }

    final suggested = current.withIncrementedBuild();

    // Determine new version
    final FlutterVersion newVersion;
    if (versionOverride != null) {
      if (!FlutterVersion.isValid(versionOverride!)) {
        print('❌ Invalid version format: "$versionOverride". '
            'Expected e.g. 1.2.0+45.');
        return;
      }
      newVersion = FlutterVersion.parse(versionOverride!);
    } else if (autoBump) {
      newVersion = suggested;
    } else {
      // Interactive: single prompt — Enter = accept suggestion,
      // custom string = use that, "n" / "no" / "skip" = skip entirely.
      print('');
      print('━' * 56);
      print('  Current version : $current');
      print('━' * 56);
      print('');
      stdout.write(
        'New version [Enter for $suggested, or type custom / "n" to skip]: ',
      );
      final raw = stdin.readLineSync()?.trim() ?? '';
      if (raw.toLowerCase() == 'n' ||
          raw.toLowerCase() == 'no' ||
          raw.toLowerCase() == 'skip') {
        print('Skipping version update.');
        return;
      }
      if (raw.isNotEmpty && !FlutterVersion.isValid(raw)) {
        print('❌ Invalid version format: "$raw". Expected e.g. 1.2.0+45.');
        return;
      }
      newVersion = raw.isEmpty ? suggested : FlutterVersion.parse(raw);
    }

    // iOS sync decision
    final ios = IosSync();
    final bool doIos;
    if (syncIos != null) {
      doIos = syncIos!;
    } else if (!_isInteractive) {
      doIos = ios.plistExists;
    } else {
      doIos = ios.plistExists &&
          _promptYn('Sync iOS project files (Info.plist & project.pbxproj)?');
    }

    // Summary + confirm (interactive only)
    if (_isInteractive) {
      print('');
      print('  pubspec.yaml    :  $current  →  $newVersion');
      if (doIos) {
        print(
          '  Info.plist      :  ${newVersion.versionName} / '
          '${newVersion.buildString}',
        );
        print(
          '  project.pbxproj :  MARKETING_VERSION=${newVersion.versionName}, '
          'CURRENT_PROJECT_VERSION=${newVersion.buildString}',
        );
      }
      print('');
      if (!_promptYn('Apply changes?')) {
        print('Update cancelled.');
        return;
      }
    }

    if (dryRun) {
      print('🔍 [dry-run] Would update pubspec.yaml  →  $newVersion');
      if (doIos) print('🔍 [dry-run] Would sync iOS files  →  $newVersion');
      return;
    }

    // Apply changes
    manager.writeVersion(newVersion);
    print('✅ pubspec.yaml → $newVersion');

    if (doIos) {
      if (ios.updatePlist(newVersion.versionName, newVersion.buildString)) {
        print(
          '✅ Info.plist → ${newVersion.versionName} / '
          '${newVersion.buildString}',
        );
      } else {
        print('⚠️  Info.plist skipped — PlistBuddy is only available on macOS.');
      }
      if (ios.updatePbxproj(newVersion.versionName, newVersion.buildString)) {
        print(
          '✅ project.pbxproj → MARKETING_VERSION=${newVersion.versionName}, '
          'BUILD=${newVersion.buildString}',
        );
      } else {
        print('⚠️  project.pbxproj not found — skipping.');
      }
    }

    print('');
    print('🔄 Running flutter pub get…');
    final result = await PlatformUtils.flutterPubGet();
    if (result.exitCode == 0) {
      print('✅ flutter pub get succeeded.');
    } else {
      print('⚠️  flutter pub get exited with code ${result.exitCode}.');
      final err = result.stderr.toString().trim();
      if (err.isNotEmpty) print(err);
    }

    print('');
    print('🚀 Done! Version: $newVersion');
  }

  void _banner() {
    const title = ' flutter_deploy ';
    print('');
    print('┌${'─' * title.length}┐');
    print('│$title│');
    print('└${'─' * title.length}┘');
    print('');
  }

  bool _promptYn(String msg, {bool defaultYes = true}) {
    final hint = defaultYes ? '[Y/n]' : '[y/N]';
    stdout.write('$msg $hint: ');
    final input = stdin.readLineSync()?.trim().toLowerCase() ?? '';
    if (input.isEmpty) return defaultYes;
    return input == 'y' || input == 'yes';
  }
}
