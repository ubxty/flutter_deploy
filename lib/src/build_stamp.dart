import 'dart:io';

/// Stamps a Dart source file with the current build datetime.
///
/// The generated file contains a class with a `static const String` field
/// set to a timestamp in `DDMMYYYYHHmm` format:
///
/// ```dart
/// class BuildInfo {
///   static const String deployedAt = "240420261541";
/// }
/// ```
class BuildStamper {
  /// Path to the Dart file to create/update.
  final String filePath;

  /// Name of the Dart class. Defaults to `BuildInfo`.
  final String className;

  /// Name of the `static const String` field. Defaults to `deployedAt`.
  final String fieldName;

  const BuildStamper({
    required this.filePath,
    this.className = 'BuildInfo',
    this.fieldName = 'deployedAt',
  });

  /// Ensures the file exists and contains the expected class structure.
  ///
  /// Returns `true` if the file was already valid, `false` if it was
  /// created or recreated.
  bool ensureFile() {
    final file = File(filePath);
    final content = file.existsSync() ? file.readAsStringSync() : '';
    final ok = content.contains('class $className {') &&
        content.contains('static const String $fieldName');
    if (ok) return true;
    Directory(file.parent.path).createSync(recursive: true);
    file.writeAsStringSync(
      'class $className {\n  static const String $fieldName = "";\n}\n',
    );
    return false;
  }

  /// Stamps the file with the current datetime and returns the timestamp string.
  ///
  /// [now] can be injected for testing; defaults to [DateTime.now].
  String stamp({DateTime? now}) {
    ensureFile();
    final ts = formatTimestamp(now ?? DateTime.now());
    final file = File(filePath);
    final updated = file.readAsStringSync().replaceFirst(
      RegExp('static const String $fieldName = ".*?";'),
      'static const String $fieldName = "$ts";',
    );
    file.writeAsStringSync(updated);
    return ts;
  }

  /// Formats [dt] as `DDMMYYYYHHmm`.
  static String formatTimestamp(DateTime dt) {
    String p(int n) => n.toString().padLeft(2, '0');
    return '${p(dt.day)}${p(dt.month)}${dt.year}${p(dt.hour)}${p(dt.minute)}';
  }
}
