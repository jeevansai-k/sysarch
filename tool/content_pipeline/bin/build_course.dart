/// Builds Sysarch course assets from `content/` into `assets/content/`.
///
///   dart run bin/build_course.dart                 # build
///   dart run bin/build_course.dart --check         # CI: fail if out of date
///   dart run bin/build_course.dart --require-complete
library;

import 'dart:io';

import 'package:content_pipeline/content_pipeline.dart';
import 'package:path/path.dart' as p;

void main(List<String> args) {
  final root = p.normalize(
    p.join(p.dirname(Platform.script.toFilePath()), '..', '..', '..'),
  );
  final contentDir = p.join(root, 'content');
  final outDir = p.join(root, 'assets', 'content');
  final check = args.contains('--check');
  final result = buildCourse(
    contentDir,
    requireComplete: args.contains('--require-complete'),
  );
  final reportFile = File(p.join(root, 'build', 'course_report.md'));
  reportFile.parent.createSync(recursive: true);
  reportFile.writeAsStringSync(result.report);
  if (result.problems.isNotEmpty) {
    stderr.writeln('${result.problems.length} problem(s):');
    for (final x in result.problems.take(60)) {
      stderr.writeln('  - $x');
    }
    exitCode = 1;
    return;
  }
  if (check) {
    final diffs = diffOutput(result, outDir);
    if (diffs.isNotEmpty) {
      stderr.writeln('Generated content is out of date:');
      for (final d in diffs.take(30)) {
        stderr.writeln('  - $d');
      }
      exitCode = 1;
      return;
    }
    stdout.writeln('Content is up to date.');
    return;
  }
  writeOutput(result, outDir);
  stdout.writeln(
    'Wrote ${result.files.length} files to ${p.relative(outDir, from: root)}',
  );
  stdout.write(result.report);
}
