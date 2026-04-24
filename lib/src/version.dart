/// Represents a Flutter app version in `major.minor.patch+build` format.
class FlutterVersion {
  final int major;
  final int minor;
  final int patch;
  final int build;

  const FlutterVersion({
    required this.major,
    required this.minor,
    required this.patch,
    required this.build,
  });

  /// Parses a version string such as `1.2.3+45` or `1.2.3`.
  factory FlutterVersion.parse(String raw) {
    final plusIdx = raw.indexOf('+');
    final vPart = plusIdx >= 0 ? raw.substring(0, plusIdx) : raw;
    final bPart =
        plusIdx >= 0 ? (int.tryParse(raw.substring(plusIdx + 1)) ?? 0) : 0;
    final parts = vPart.split('.');
    return FlutterVersion(
      major: parts.length > 0 ? (int.tryParse(parts[0]) ?? 1) : 1,
      minor: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
      patch: parts.length > 2 ? (int.tryParse(parts[2]) ?? 0) : 0,
      build: bPart,
    );
  }

  /// Returns a copy with the build number incremented by 1.
  FlutterVersion withIncrementedBuild() =>
      FlutterVersion(major: major, minor: minor, patch: patch, build: build + 1);

  /// Returns a copy with a specific build number.
  FlutterVersion withBuild(int newBuild) =>
      FlutterVersion(major: major, minor: minor, patch: patch, build: newBuild);

  /// The `major.minor.patch` portion of the version.
  String get versionName => '$major.$minor.$patch';

  /// The build number as a string.
  String get buildString => '$build';

  @override
  String toString() => '$versionName+$build';

  /// Returns true if [v] is a valid Flutter version string.
  static bool isValid(String v) =>
      RegExp(r'^\d+\.\d+\.\d+\+\d+$').hasMatch(v) ||
      RegExp(r'^\d+\.\d+\.\d+$').hasMatch(v);
}
