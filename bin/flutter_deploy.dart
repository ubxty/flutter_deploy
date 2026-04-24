import 'dart:io';

import 'package:args/args.dart';
import 'package:flutter_deploy/flutter_deploy.dart';

Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addFlag(
      'help',
      abbr: 'h',
      negatable: false,
      help: 'Print usage information.',
    )
    ..addFlag(
      'bump',
      abbr: 'b',
      negatable: false,
      help: 'Auto-increment the build number without prompting.',
    )
    ..addOption(
      'version',
      abbr: 'v',
      help: 'Set an explicit version string, e.g. 1.2.0+45.',
      valueHelp: 'x.y.z+n',
    )
    ..addFlag(
      'ios',
      defaultsTo: false,
      negatable: true,
      help:
          'Force (--ios) or skip (--no-ios) iOS project file sync.\n'
          'Default: auto-detected from the presence of iOS project files.',
    )
    ..addOption(
      'stamp',
      help: 'Path to a Dart file to stamp with the current build timestamp.',
      valueHelp: 'path',
    )
    ..addFlag(
      'no-stamp',
      negatable: false,
      help: 'Skip build timestamp stamping.',
    )
    ..addFlag(
      'dry-run',
      negatable: false,
      help: 'Preview changes without writing any files or running commands.',
    );

  late final ArgResults parsed;
  try {
    parsed = parser.parse(args);
  } on FormatException catch (e) {
    print('Error: ${e.message}\n');
    _printUsage(parser);
    exit(1);
  }

  if (parsed['help'] as bool) {
    _printUsage(parser);
    return;
  }

  await DeployRunner(
    dryRun: parsed['dry-run'] as bool,
    autoBump: parsed['bump'] as bool,
    versionOverride: parsed['version'] as String?,
    stampFilePath: parsed['stamp'] as String?,
    skipStamp: parsed['no-stamp'] as bool,
    syncIos: parsed.wasParsed('ios') ? (parsed['ios'] as bool) : null,
  ).run();
}

void _printUsage(ArgParser parser) {
  print('''
flutter_deploy — Flutter version & deployment utility

Usage: flutter_deploy [options]

${parser.usage}

Examples:
  flutter_deploy                               Interactive mode (default)
  flutter_deploy --bump                        Auto-increment build number
  flutter_deploy -v 1.2.0+50                  Set an explicit version
  flutter_deploy --bump --stamp lib/b.dart    Bump and stamp a build-info file
  flutter_deploy --bump --no-ios              Bump without iOS sync
  flutter_deploy --dry-run                    Preview only — no file changes
''');
}
