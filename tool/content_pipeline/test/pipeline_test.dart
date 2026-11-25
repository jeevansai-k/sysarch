@Tags(['upstream'])
library;

import 'dart:io';

import 'package:content_pipeline/content_pipeline.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Runs the real pipeline in --check mode against the pinned upstream clone:
/// the committed assets must be exactly reproducible.
void main() {
  final projectRoot = p.normalize(p.join(Directory.current.path, '..', '..'));
  final hasUpstream = Directory(
    p.join(projectRoot, 'resource', 'system-design-primer'),
  ).existsSync();

  test(
    'committed assets/content is reproducible (--check)',
    () async {
      final r = await runPipeline(
        PipelineOptions(projectRoot: projectRoot, check: true),
      );
      expect(r.errors, isEmpty);
      expect(r.counts['topics'], greaterThanOrEqualTo(20));
      expect(r.counts['cardsAnki'], 56);
      expect(r.counts['exercises'], 14);
    },
    skip: hasUpstream ? false : 'upstream clone not present',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
