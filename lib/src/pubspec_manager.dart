import 'dart:io';

import 'version.dart';

/// Reads and writes the `version:` field in a Flutter `pubspec.yaml`.
class PubspecManager {
  /// Path to the `pubspec.yaml` file. Defaults to `pubspec.yaml` in the cwd.
  final String path;

  const PubspecManager({this.path = 'pubspec.yaml'});

  /// Returns the current version, or `null` if the file or version line is missing.
  FlutterVersion? readVersion() {
    final file = File(path);
    if (!file.existsSync()) return null;
    final match = RegExp(r'^version:\s+(.+)$', multiLine: true)
        .firstMatch(file.readAsStringSync());
    if (match == null) return null;
    return FlutterVersion.parse(match.group(1)!.trim());
  }

  /// Writes [version] to the `version:` line.
  ///
  /// Returns `true` if the file was updated, `false` if the file was not found
  /// or the version line was already identical.
  bool writeVersion(FlutterVersion version) {
    final file = File(path);
    if (!file.existsSync()) return false;
    final content = file.readAsStringSync();
    final updated = content.replaceFirst(
      RegExp(r'^version:\s+.+$', multiLine: true),
      'version: $version',
    );
    if (content == updated) return false;
    file.writeAsStringSync(updated);
    return true;
  }
}
