import 'dart:convert';
import 'dart:io';

import 'package:markdown/markdown.dart' as md;
import 'package:path/path.dart' as p;

import 'blocks.dart';
import 'code_tokens.dart';
import 'config.dart';
import 'convert_context.dart';
import 'markdown_blocks.dart';
import 'model.dart';
import 'slug.dart';

/// Parses system-design and OOD solutions into guided exercises (§6.1 step 4).
class SolutionParser {
  SolutionParser({
    required this.repoRoot,
    required this.ctx,
    required this.lock,
    required this.frameworkSteps,
  });

  final String repoRoot;
  final ConvertContext ctx;
  final LockConfig lock;

  /// "step-1" → section ID of the matching step in the interview topic.
  final Map<String, String> frameworkSteps;

  Exercise parse(ExerciseConfig c, int order) =>
      c.kind == 'system' ? _system(c, order) : _ood(c, order);

  Exercise _system(ExerciseConfig c, int order) {
    final rel = '${c.dir}/README.md';
    final nodes = parseMarkdown(File(p.join(repoRoot, rel)).readAsStringSync());
    final conv = MdToBlocks(ctx, baseDir: c.dir, origin: 'exercise:${c.id}');
    return _fromNodes(c, order, nodes, conv, sourceUrl: lock.blobUrl(rel));
  }

  Exercise _ood(ExerciseConfig c, int order) {
    final nbRel = '${c.dir}/${c.notebook}';
    final nb =
        jsonDecode(File(p.join(repoRoot, nbRel)).readAsStringSync())
            as Map<String, Object?>;
    final markdown = StringBuffer();
    for (final cell in (nb['cells'] as List).cast<Map<String, Object?>>()) {
      if (cell['cell_type'] != 'markdown') continue;
      final src = (cell['source'] as List).join();
      if (src.trimLeft().startsWith('This notebook was prepared by')) continue;
      markdown
        ..writeln(src)
        ..writeln();
    }
    final nodes = parseMarkdown(markdown.toString());
    final conv = MdToBlocks(ctx, baseDir: c.dir, origin: 'exercise:${c.id}');
    final ex = _fromNodes(
      c,
      order,
      nodes,
      conv,
      sourceUrl: lock.blobUrl(nbRel),
    );
    // The canonical solution code lives in the .py file.
    if (c.code != null) {
      final code = File(
        p.join(repoRoot, c.dir, c.code!),
      ).readAsStringSync().replaceAll(RegExp(r'\s+$'), '');
      final solution = ex.steps.where((s) => s.id == 'solution').firstOrNull;
      final block = codeBlock(code, 'python');
      if (solution != null) {
        solution.blocks = [...solution.blocks, block];
      } else {
        ex.steps.add(
          ExerciseStep(id: 'solution', title: 'Solution', blocks: [block]),
        );
      }
    }
    return ex;
  }

  Exercise _fromNodes(
    ExerciseConfig c,
    int order,
    List<md.Node> nodes,
    MdToBlocks conv, {
    required String sourceUrl,
  }) {
    bool isH(md.Node n, String tag) => n is md.Element && n.tag == tag;
    final h1 = nodes.indexWhere((n) => isH(n, 'h1'));
    final title = h1 >= 0 ? mdText(nodes[h1]).trim() : c.id;
    final h2s = [
      for (var i = 0; i < nodes.length; i++)
        if (isH(nodes[i], 'h2')) i,
    ];
    final introEnd = h2s.isEmpty ? nodes.length : h2s.first;
    final problem = conv.convert(nodes.sublist(h1 + 1, introEnd));
    final steps = <ExerciseStep>[];
    final used = <String>{};
    for (var k = 0; k < h2s.length; k++) {
      final start = h2s[k];
      final end = k + 1 < h2s.length ? h2s[k + 1] : nodes.length;
      final stepTitle = mdText(nodes[start]).trim();
      var id = idSlug(stepTitle);
      final stepNo = RegExp(r'^step-(\d+)').firstMatch(id)?.group(1);
      if (stepNo != null) id = 'step-$stepNo';
      while (!used.add(id)) {
        id = '$id-x';
      }
      steps.add(
        ExerciseStep(
          id: id,
          title: stepTitle,
          blocks: conv.convert(nodes.sublist(start + 1, end), headingShift: -1),
          frameworkSectionId: stepNo == null
              ? null
              : frameworkSteps['step-$stepNo'],
        ),
      );
    }
    return Exercise(
      id: c.id,
      kind: c.kind,
      title: title,
      order: order,
      problem: problem.isEmpty
          ? [
              ParagraphBlock([Span(title)]),
            ]
          : problem,
      steps: steps,
      sourceUrl: sourceUrl,
    );
  }
}
