// Builds Sysarch content assets from the pinned system-design-primer clone.
//
//   dart run tool/content_pipeline/bin/build_content.dart          # build
//   dart run tool/content_pipeline/bin/build_content.dart --check  # CI: verify
//
// Options: --check, --force-images, --update-lock, --project-root <dir>.

import 'dart:io';

import 'package:content_pipeline/content_pipeline.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  if (args.contains('-h') || args.contains('--help')) {
    stdout.writeln(
      'Usage: build_content.dart [--check] [--force-images] [--update-lock] [--project-root <dir>]',
    );
    return;
  }
  final rootIndex = args.indexOf('--project-root');
  final projectRoot = rootIndex >= 0
      ? p.normalize(p.absolute(args[rootIndex + 1]))
      : p.normalize(
          p.join(p.dirname(Platform.script.toFilePath()), '..', '..', '..'),
        );

  final sw = Stopwatch()..start();
  final result = await runPipeline(
    PipelineOptions(
      projectRoot: projectRoot,
      check: args.contains('--check'),
      forceImages: args.contains('--force-images'),
      updateLock: args.contains('--update-lock'),
    ),
  );
  for (final w in result.warnings.toSet()) {
    stdout.writeln('warning: $w');
  }
  for (final e in result.errors) {
    stderr.writeln('error: $e');
  }
  stdout
    ..writeln()
    ..writeln(
      result.counts.entries.map((e) => '${e.key}=${e.value}').join('  '),
    )
    ..writeln('Report: ${p.relative(result.reportPath, from: projectRoot)}')
    ..writeln(
      '${result.ok ? 'OK' : 'FAILED'} in ${sw.elapsed.inMilliseconds} ms',
    );
  exitCode = result.ok ? 0 : 1;
}
