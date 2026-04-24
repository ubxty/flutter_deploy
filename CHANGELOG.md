# Changelog

## 0.0.1

- Initial release.
- Interactive version bumping with auto-incremented build number suggestion.
- Non-interactive / CI-friendly flags: `--bump`, `--version`, `--dry-run`, `--no-ios`, `--stamp`, `--no-stamp`.
- iOS project file sync: `Info.plist` (via PlistBuddy on macOS) and `project.pbxproj` (pure Dart, all platforms).
- Optional build timestamp stamping — writes a `static const String` to a Dart source file in `DDMMYYYYHHmm` format.
- Automatic `fvm` detection.
- Cross-platform: macOS, Linux, Windows.
