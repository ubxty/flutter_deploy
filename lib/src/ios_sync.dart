import 'dart:io';

/// Syncs version information into iOS project files.
///
/// - `Info.plist` — updated via `PlistBuddy` (macOS only).
/// - `project.pbxproj` — updated via pure Dart string replacement (all platforms).
class IosSync {
  /// Path to `ios/Runner/Info.plist`.
  final String plistPath;

  /// Path to `ios/Runner.xcodeproj/project.pbxproj`.
  final String pbxprojPath;

  static const _plistBuddy = '/usr/libexec/PlistBuddy';

  const IosSync({
    this.plistPath = 'ios/Runner/Info.plist',
    this.pbxprojPath = 'ios/Runner.xcodeproj/project.pbxproj',
  });

  /// Whether an `Info.plist` file exists at [plistPath].
  bool get plistExists => File(plistPath).existsSync();

  /// Whether `PlistBuddy` is available (macOS only).
  bool get plistBuddyAvailable => File(_plistBuddy).existsSync();

  /// Updates `CFBundleShortVersionString` and `CFBundleVersion` in `Info.plist`.
  ///
  /// Returns `false` if `PlistBuddy` is unavailable or the file does not exist.
  bool updatePlist(String versionName, String buildNumber) {
    if (!plistBuddyAvailable || !plistExists) return false;
    final r1 = Process.runSync(_plistBuddy, [
      '-c',
      'Set :CFBundleShortVersionString $versionName',
      plistPath,
    ]);
    final r2 = Process.runSync(_plistBuddy, [
      '-c',
      'Set :CFBundleVersion $buildNumber',
      plistPath,
    ]);
    return r1.exitCode == 0 && r2.exitCode == 0;
  }

  /// Replaces `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` in
  /// `project.pbxproj`. All occurrences are replaced (Xcode typically has two).
  ///
  /// Returns `false` if the file does not exist.
  bool updatePbxproj(String versionName, String buildNumber) {
    final file = File(pbxprojPath);
    if (!file.existsSync()) return false;
    var content = file.readAsStringSync();
    content = content.replaceAll(
      RegExp(r'CURRENT_PROJECT_VERSION = \d+;'),
      'CURRENT_PROJECT_VERSION = $buildNumber;',
    );
    content = content.replaceAll(
      RegExp(r'MARKETING_VERSION = [\d.]+;'),
      'MARKETING_VERSION = $versionName;',
    );
    file.writeAsStringSync(content);
    return true;
  }
}
