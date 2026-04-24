/// flutter_deploy — Flutter version & deployment utility.
///
/// Provides classes for version bumping, iOS project file sync, build
/// timestamp stamping, and cross-platform Flutter command execution.
///
/// **CLI usage** (after `dart pub global activate flutter_deploy`):
/// ```sh
/// flutter_deploy          # interactive
/// flutter_deploy --bump   # auto-increment build number (CI-friendly)
/// ```
///
/// **Programmatic usage**:
/// ```dart
/// import 'package:flutter_deploy/flutter_deploy.dart';
///
/// final version = PubspecManager().readVersion()!.withIncrementedBuild();
/// PubspecManager().writeVersion(version);
/// ```
library flutter_deploy;

export 'src/build_stamp.dart';
export 'src/ios_sync.dart';
export 'src/platform_utils.dart';
export 'src/pubspec_manager.dart';
export 'src/runner.dart';
export 'src/version.dart';
