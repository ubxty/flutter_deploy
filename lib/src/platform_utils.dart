import 'dart:io';

/// Cross-platform helpers for running system commands.
abstract class PlatformUtils {
  /// Returns `true` if [cmd] is found on the system PATH.
  static bool hasCommand(String cmd) {
    try {
      final result = Platform.isWindows
          ? Process.runSync('where', [cmd], runInShell: true)
          : Process.runSync('which', [cmd], runInShell: true);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Returns the Flutter executable and its base arguments, detecting `fvm`
  /// automatically when present.
  ///
  /// Examples:
  /// - `['fvm', 'flutter']` when fvm is on PATH
  /// - `['flutter']` otherwise
  static List<String> get flutterArgs {
    if (hasCommand('fvm')) return ['fvm', 'flutter'];
    return ['flutter'];
  }

  /// Runs `flutter pub get` in [workingDirectory] (defaults to the current
  /// working directory).
  static Future<ProcessResult> flutterPubGet({String? workingDirectory}) {
    final args = flutterArgs;
    return Process.run(
      args.first,
      [...args.skip(1), 'pub', 'get'],
      runInShell: true,
      workingDirectory: workingDirectory,
    );
  }
}
