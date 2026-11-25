import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'anki.dart';
import 'blocks.dart';
import 'config.dart';
import 'derive.dart';
import 'html_blocks.dart';
import 'images.dart';
import 'markdown_blocks.dart';
import 'model.dart';
import 'readme.dart';
import 'report.dart';
import 'resolver.dart';
import 'solutions.dart';
import 'slug.dart';

const schemaVersion = 1;

class PipelineOptions {
  PipelineOptions({
    required this.projectRoot,
    this.check = false,
    this.forceImages = false,
    this.updateLock = false,
  });
  final String projectRoot;
  final bool check;
  final bool forceImages;
  final bool updateLock;

  String get toolDir => p.join(projectRoot, 'tool', 'content_pipeline');
  String get configDir => p.join(toolDir, 'config');
  String get repoRoot =>
      p.join(projectRoot, 'resource', 'system-design-primer');
  String get assetsDir => p.join(projectRoot, 'assets', 'content');
  String get reportPath => p.join(projectRoot, 'build', 'content_report.md');
}

class PipelineResult {
  PipelineResult(this.errors, this.warnings, this.counts, this.reportPath);
  final List<String> errors;
  final List<String> warnings;
  final Map<String, int> counts;
  final String reportPath;
  bool get ok => errors.isEmpty;
}

/// Anki decks in the upstream repo → deck IDs and titles.
const _decks = [
  ('System Design.apkg', 'system-design', 'System design'),
  ('System Design Exercises.apkg', 'exercises', 'System design exercises'),
  ('OO Design.apkg', 'ood', 'Object-oriented design'),
];

const _allowedRoutes = {'/learn', '/practice', '/practice/ood', '/review'};

Future<PipelineResult> runPipeline(PipelineOptions o) async {
  final errors = <String>[];
  final warnings = <String>[];
  var cfg = PipelineConfig.load(o.configDir);

  // 1. Pinned upstream.
  if (!Directory(o.repoRoot).existsSync()) {
    errors.add('Upstream clone not found at ${o.repoRoot}');
    return PipelineResult(errors, warnings, {}, o.reportPath);
  }
  final head = (await Process.run('git', [
    '-C',
    o.repoRoot,
    'rev-parse',
    'HEAD',
  ])).stdout.toString().trim();
  if (head != cfg.lock.commit) {
    if (!o.updateLock) {
      errors.add(
        'Upstream HEAD $head != locked ${cfg.lock.commit}. Check out the locked commit or pass --update-lock.',
      );
      return PipelineResult(errors, warnings, {}, o.reportPath);
    }
    final date = (await Process.run('git', [
      '-C',
      o.repoRoot,
      'log',
      '-1',
      '--format=%cI',
    ])).stdout.toString().trim();
    final lockFile = File(p.join(o.configDir, 'content.lock.json'));
    final lock =
        jsonDecode(lockFile.readAsStringSync()) as Map<String, Object?>;
    lock['upstreamCommit'] = head;
    lock['upstreamCommitDate'] = date;
    lockFile.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(lock)}\n',
    );
    cfg = PipelineConfig.load(o.configDir);
  }

  // 2. README structure.
  final doc = ReadmeDoc.parse(
    File(p.join(o.repoRoot, 'README.md')).readAsStringSync(),
  );
  final (tracks, plans) = planReadme(doc, cfg.topicMap, errors.add);

  final anchorIndex = <String, LinkTarget>{};
  for (final plan in plans) {
    anchorIndex[plan.topic.anchor] = TopicTarget(plan.topic.id);
    for (final s in plan.sections) {
      if (s.anchor != null) anchorIndex[s.anchor!] = SectionTarget(s.id);
    }
  }
  for (final e in cfg.exercises) {
    if (e.readmeAnchor != null) {
      anchorIndex[e.readmeAnchor!] = ExerciseTarget(e.id);
    }
  }
  _checkCoverage(doc, plans, cfg, warnings);

  final images = ImageRegistry(
    repoRoot: o.repoRoot,
    config: cfg.images,
    warn: warnings.add,
  );
  final resolver = ContentResolver(
    config: cfg,
    images: images,
    anchorIndex: anchorIndex,
    exerciseDirs: {for (final e in cfg.exercises) e.dir: e.id},
    warnings: warnings,
  );

  // 3. Lessons.
  for (final plan in plans) {
    convertTopic(
      doc,
      plan,
      MdToBlocks(resolver, baseDir: '', origin: 'topic:${plan.topic.id}'),
    );
  }
  final topics = [for (final pl in plans) pl.topic];

  // 4. Exercises.
  final interview = topics
      .where((t) => t.id == 'interview-approach')
      .firstOrNull;
  final framework = <String, String>{
    for (final s in interview?.sections ?? const <Section>[])
      if (RegExp(r'^Step (\d+)').hasMatch(s.title))
        'step-${RegExp(r'^Step (\d+)').firstMatch(s.title)!.group(1)}': s.id,
  };
  final parser = SolutionParser(
    repoRoot: o.repoRoot,
    ctx: resolver,
    lock: cfg.lock,
    frameworkSteps: framework,
  );
  final exercises = <Exercise>[];
  for (var i = 0; i < cfg.exercises.length; i++) {
    final c = cfg.exercises[i];
    final ex = parser.parse(c, i);
    if (c.readmeAnchor != null) {
      final h = doc.byAnchor(c.readmeAnchor!);
      if (h == null) {
        errors.add('exercises.yaml: README anchor ${c.readmeAnchor} not found');
      } else {
        final next =
            doc.headings
                .where((x) => x.nodeIndex > h.nodeIndex)
                .firstOrNull
                ?.nodeIndex ??
            doc.nodes.length;
        final blocks = MdToBlocks(
          resolver,
          baseDir: '',
          origin: 'exercise:${c.id}',
        ).convert(doc.nodes.sublist(h.nodeIndex + 1, next));
        ex.coverImage = walkBlocks(
          blocks,
        ).whereType<FigureBlock>().firstOrNull?.imageId;
      }
    }
    // Related topics come from the solution's own steps; the generic
    // "Additional talking points" links to every topic, so it is skipped.
    final allBlocks = [
      ...ex.problem,
      for (final s in ex.steps)
        if (s.id != 'additional-talking-points') ...s.blocks,
    ];
    for (final span in walkSpans(allBlocks)) {
      switch (span.link) {
        case TopicTarget(:final id):
          ex.relatedTopics.add(id);
        case SectionTarget(:final id):
          ex.relatedTopics.add(id.split('.').first);
        default:
          break;
      }
    }
    exercises.add(ex);
  }

  // 5. Anki cards.
  final cards = <Card>[];
  final sectionByTitle = <String, (String, String?)>{};
  for (final t in topics) {
    sectionByTitle.putIfAbsent(idSlug(t.title), () => (t.id, null));
    for (final s in t.sections) {
      sectionByTitle.putIfAbsent(idSlug(s.title), () => (t.id, s.id));
    }
  }
  final exerciseByTitle = {for (final e in exercises) idSlug(e.title): e.id};
  var cardOrder = 0;
  for (final (file, deck, _) in _decks) {
    final notes = readApkg(
      p.join(o.repoRoot, 'resources', 'flash_cards', file),
    );
    for (var n = 0; n < notes.length; n++) {
      final note = notes[n];
      final origin = 'card:$deck:${n + 1}';
      final conv = HtmlToBlocks(resolver, baseDir: '', origin: origin);
      final front = conv.convert(note.fields.isNotEmpty ? note.fields[0] : '');
      final back = conv.convert(
        note.fields.length > 1 ? note.fields.sublist(1).join('\n') : '',
      );
      final card = Card(
        id: note.cardId,
        deck: deck,
        origin: CardOrigin.anki,
        front: front,
        back: back,
        order: cardOrder++,
      );
      final key = idSlug(card.frontText);
      final override = cfg.cardOverrides[card.id];
      if (override != null) {
        card
          ..topicId = override['topic']
          ..sectionId = override['section']
          ..exerciseId = override['exercise'];
      } else if (exerciseByTitle.containsKey(key)) {
        card.exerciseId = exerciseByTitle[key];
      } else if (sectionByTitle.containsKey(key)) {
        final (t, s) = sectionByTitle[key]!;
        card
          ..topicId = t
          ..sectionId = s;
      }
      cards.add(card);
    }
  }

  // 6. Derived study material (D1).
  final deriver = Deriver(topics, excludeTopics: {'interview-approach'});
  final excluded = cfg.derivedExclude;
  final derivedCards = deriver
      .cards()
      .where((c) => !excluded.contains(c.id))
      .toList();
  final questions = [
    ...deriver.termQuestions(),
    ...deriver.numericQuestions(),
  ].where((q) => !excluded.contains(q.id)).toList();
  final glossary = deriver
      .glossary()
      .where((g) => !excluded.contains('glossary-${g.id}'))
      .toList();
  final quizzes = <String, List<QuizQuestion>>{};
  for (final q in questions) {
    quizzes.putIfAbsent(q.topicId, () => []).add(q);
  }
  quizzes.removeWhere((_, qs) => qs.length < 3);

  // 7. Images: stable IDs, alt text, encoding.
  images.finalize();
  FigureBlock Function(FigureBlock) figureFix(String context) => (f) {
    final id = f.imageId == null ? null : images.idForPath[f.imageId!];
    final base = 'Diagram: $context';
    final alt = f.caption == null ? base : '$base. ${f.caption}';
    return FigureBlock(
      imageId: id,
      alt: alt,
      caption: f.caption,
      sourceTitle: f.sourceTitle,
      sourceUrl: f.sourceUrl,
      originalSrc: f.originalSrc,
    );
  };
  for (final t in topics) {
    for (final s in t.sections) {
      s.blocks = mapFigures(
        s.blocks,
        figureFix(s.level == 0 ? t.title : '${t.title} — ${s.title}'),
      );
    }
  }
  for (final e in exercises) {
    e.problem = mapFigures(e.problem, figureFix(e.title));
    for (final s in e.steps) {
      s.blocks = mapFigures(s.blocks, figureFix('${e.title} — ${s.title}'));
    }
    if (e.coverImage != null) e.coverImage = images.idForPath[e.coverImage!];
  }
  for (final c in [...cards, ...derivedCards]) {
    c.front = mapFigures(c.front, figureFix(c.frontText));
    c.back = mapFigures(c.back, figureFix(c.frontText));
  }

  final previousImages = _readPrevious(p.join(o.assetsDir, 'images.json'));
  await images.encodeAll(
    outDir: o.assetsDir,
    previous: previousImages,
    force: o.forceImages,
    checkOnly: o.check,
    error: errors.add,
  );

  // 8. Validate.
  final allCards = [...cards, ...derivedCards];
  _validate(
    errors: errors,
    warnings: warnings,
    topics: topics,
    cards: allCards,
    exercises: exercises,
    questions: quizzes.values.expand((q) => q).toList(),
    resolver: resolver,
  );
  final ids = _ids(topics, allCards, exercises, quizzes, images.assets);
  _checkRemovedIds(o, cfg, ids, errors);

  // 9. Emit.
  final outDir = o.check
      ? Directory.systemTemp.createTempSync('sysarch_check_').path
      : o.assetsDir;
  final files = <String, Object?>{};
  files['tracks.json'] = [for (final t in tracks) t.toJson()];
  for (final t in topics) {
    files['topics/${t.id}.json'] = t.toJson(sourceBaseUrl: cfg.lock.readmeUrl);
  }
  for (final (_, deck, title) in [
    ..._decks,
    ('', 'derived', 'Derived from lessons'),
  ]) {
    files['cards/$deck.json'] = {
      'deck': deck,
      'title': title,
      'cards': [
        for (final c in allCards.where((c) => c.deck == deck)) c.toJson(),
      ],
    };
  }
  for (final e in exercises) {
    files['exercises/${e.id}.json'] = e.toJson();
  }
  for (final e in quizzes.entries) {
    files['quizzes/${e.key}.json'] = {
      'topic': e.key,
      'questions': [for (final q in e.value) q.toJson()],
    };
  }
  files['glossary.json'] = [for (final g in glossary) g.toJson()];
  files['images.json'] = [for (final a in images.assets) a.toJson()];
  files['attribution.json'] = _attribution(cfg);
  files['ids.json'] = ids;

  final encoded = <String, String>{
    for (final e in files.entries)
      e.key: '${const JsonEncoder.withIndent('  ').convert(e.value)}\n',
  };
  final hash = sha256
      .convert(
        utf8.encode(
          (encoded.keys.toList()..sort())
              .map((k) => '$k\n${encoded[k]}')
              .join(),
        ),
      )
      .toString();
  final counts = {
    'tracks': tracks.length,
    'topics': topics.length,
    'sections': topics.fold(0, (a, t) => a + t.sections.length),
    'cardsAnki': cards.length,
    'cardsDerived': derivedCards.length,
    'quizzes': quizzes.length,
    'quizQuestions': quizzes.values.fold(0, (a, q) => a + q.length),
    'exercises': exercises.length,
    'glossary': glossary.length,
    'images': images.assets.length,
    'imagesMissing': images.missing.length,
  };
  encoded['content_manifest.json'] =
      '${const JsonEncoder.withIndent('  ').convert({
        'schemaVersion': schemaVersion,
        'contentVersion': hash.substring(0, 16),
        'locale': cfg.lock.locale,
        'upstream': {'repo': cfg.lock.repo, 'commit': cfg.lock.commit, 'commitDate': cfg.lock.commitDate},
        'counts': counts,
        'files': encoded.keys.toList()..sort(),
      })}\n';

  // Remove stale JSON in normal mode; write everything.
  if (!o.check) {
    for (final dir in ['topics', 'cards', 'exercises', 'quizzes']) {
      final d = Directory(p.join(outDir, dir));
      if (d.existsSync()) d.deleteSync(recursive: true);
    }
    final keep = {for (final a in images.assets) p.join(outDir, a.file)};
    final imgDir = Directory(p.join(outDir, 'images'));
    if (imgDir.existsSync()) {
      for (final f in imgDir.listSync().whereType<File>()) {
        if (!keep.contains(f.path)) f.deleteSync();
      }
    }
  }
  for (final e in encoded.entries) {
    final f = File(p.join(outDir, e.key));
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(e.value);
  }

  if (o.check) {
    _compareJson(o.assetsDir, outDir, errors);
    Directory(outDir).deleteSync(recursive: true);
  }

  // 10. Report.
  final report = buildReport(
    counts: counts,
    errors: errors,
    warnings: warnings,
    topics: topics,
    cards: allCards,
    quizzes: quizzes,
    exercises: exercises,
    glossary: glossary,
    images: images,
    lock: cfg.lock,
    cwebp: await ImageRegistry.cwebpVersion(),
    contentVersion: hash.substring(0, 16),
  );
  File(o.reportPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(report);

  return PipelineResult(errors, warnings, counts, o.reportPath);
}

void _checkCoverage(
  ReadmeDoc doc,
  List<TopicPlan> plans,
  PipelineConfig cfg,
  List<String> warnings,
) {
  final covered = <String>{};
  for (final pl in plans) {
    covered.add(pl.topic.anchor);
    for (final s in pl.sections) {
      if (s.anchor != null) covered.add(s.anchor!);
    }
  }
  final exerciseAnchors = {for (final e in cfg.exercises) ?e.readmeAnchor};
  for (final h in doc.headings) {
    if (covered.contains(h.anchor) || exerciseAnchors.contains(h.anchor)) {
      continue;
    }
    if (cfg.topicMap.ignoredHeadings.contains(h.anchor)) continue;
    // Children of ignored headings are ignored too.
    final parent = doc.headings.lastWhere(
      (x) => x.nodeIndex < h.nodeIndex && x.level < h.level,
      orElse: () => h,
    );
    if (parent != h &&
        (cfg.topicMap.ignoredHeadings.contains(parent.anchor) ||
            exerciseAnchors.contains(parent.anchor))) {
      continue;
    }
    warnings.add(
      'README heading not mapped to a topic: "${h.text}" (#${h.anchor})',
    );
  }
}

void _validate({
  required List<String> errors,
  required List<String> warnings,
  required List<Topic> topics,
  required List<Card> cards,
  required List<Exercise> exercises,
  required List<QuizQuestion> questions,
  required ContentResolver resolver,
}) {
  final topicIds = {for (final t in topics) t.id};
  final sectionIds = <String>{};
  for (final t in topics) {
    if (!t.sections.any((s) => s.kind == SectionKind.lesson && s.words > 0)) {
      errors.add('Topic ${t.id} has no lesson text');
    }
    for (final s in t.sections) {
      if (!sectionIds.add(s.id)) errors.add('Duplicate section ID ${s.id}');
    }
  }
  final exerciseIds = {for (final e in exercises) e.id};
  final cardIds = <String>{};
  for (final c in cards) {
    if (!cardIds.add(c.id)) errors.add('Duplicate card ID ${c.id}');
    if (c.topicId == null && c.exerciseId == null) {
      errors.add(
        'Card ${c.id} ("${c.frontText.replaceAll('\n', ' ')}") has no topic or exercise — add it to card_overrides.yaml',
      );
    }
    if (c.back.isEmpty) errors.add('Card ${c.id} has an empty answer');
  }
  for (final e in exercises) {
    if (e.steps.isEmpty) errors.add('Exercise ${e.id} has no steps');
  }
  final qIds = <String>{};
  for (final q in questions) {
    if (!qIds.add(q.id)) errors.add('Duplicate quiz question ID ${q.id}');
    if (q.answer < 0 || q.options.toSet().length != q.options.length) {
      errors.add('Quiz question ${q.id} has invalid options');
    }
  }

  void checkLinks(String where, Iterable<Block> blocks) {
    for (final s in walkSpans(blocks)) {
      final ok = switch (s.link) {
        null || UrlTarget() => true,
        TopicTarget(:final id) => topicIds.contains(id),
        SectionTarget(:final id) => sectionIds.contains(id),
        ExerciseTarget(:final id) => exerciseIds.contains(id),
        RouteTarget(:final path) => _allowedRoutes.contains(path),
      };
      if (!ok) {
        errors.add('Broken internal link in $where: ${s.link!.toJson()}');
      }
    }
  }

  for (final t in topics) {
    for (final s in t.sections) {
      checkLinks(s.id, s.blocks);
    }
  }
  for (final c in cards) {
    checkLinks(c.id, [...c.front, ...c.back]);
  }
  for (final e in exercises) {
    checkLinks(e.id, [...e.problem, for (final s in e.steps) ...s.blocks]);
  }
  for (final u in resolver.unresolved.entries) {
    errors.add(
      'Unresolved README anchor #${u.key} (in ${u.value.join(', ')}) — add it to anchor_redirects',
    );
  }
}

Map<String, List<String>> _ids(
  List<Topic> topics,
  List<Card> cards,
  List<Exercise> exercises,
  Map<String, List<QuizQuestion>> quizzes,
  List<ImageAsset> images,
) {
  List<String> sorted(Iterable<String> it) => it.toList()..sort();
  return {
    'topics': sorted(topics.map((t) => t.id)),
    'sections': sorted(topics.expand((t) => t.sections).map((s) => s.id)),
    'cards': sorted(cards.map((c) => c.id)),
    'exercises': sorted(exercises.map((e) => e.id)),
    'quizQuestions': sorted(quizzes.values.expand((q) => q).map((q) => q.id)),
    'images': sorted(images.map((i) => i.id)),
  };
}

void _checkRemovedIds(
  PipelineOptions o,
  PipelineConfig cfg,
  Map<String, List<String>> ids,
  List<String> errors,
) {
  final prevFile = File(p.join(o.assetsDir, 'ids.json'));
  if (!prevFile.existsSync()) return;
  final prev = jsonDecode(prevFile.readAsStringSync()) as Map<String, Object?>;
  for (final kind in ['topics', 'sections', 'cards', 'exercises', 'images']) {
    final before = {...((prev[kind] as List?) ?? const []).cast<String>()};
    final now = {...ids[kind]!};
    for (final removed in before.difference(now)) {
      if (!cfg.idAliases.containsKey(removed) &&
          !cfg.derivedExclude.contains(removed)) {
        errors.add(
          '$kind ID "$removed" disappeared. Add it to id_aliases.yaml (rename → new ID, or null if removed).',
        );
      }
    }
  }
}

Map<String, Map<String, Object?>> _readPrevious(String path) {
  final f = File(path);
  if (!f.existsSync()) return {};
  final list = (jsonDecode(f.readAsStringSync()) as List)
      .cast<Map<String, Object?>>();
  return {for (final e in list) e['id'] as String: e};
}

Map<String, Object?> _attribution(PipelineConfig cfg) => {
  'work': 'The System Design Primer',
  'author': 'Donne Martin',
  'copyright': 'Copyright 2017 Donne Martin',
  'license': 'Creative Commons Attribution 4.0 International (CC BY 4.0)',
  'licenseUrl': 'http://creativecommons.org/licenses/by/4.0/',
  'sourceUrl': cfg.lock.repo.replaceAll(RegExp(r'\.git$'), ''),
  'upstreamCommit': cfg.lock.commit,
  'changes': [
    'Converted from Markdown, Jupyter notebooks and Anki decks into the Sysarch app format.',
    'Split into tracks, topics and sections; styling removed.',
    'Images re-encoded to WebP and resized to at most 2048 px wide.',
    'Additional review cards, quiz questions and glossary entries were generated from the original text.',
  ],
  'notAffiliated':
      'Sysarch is not affiliated with or endorsed by the original author.',
  'thirdPartyImages':
      'Some diagrams credit third-party sources; each keeps its original "Source" credit.',
};

void _compareJson(String expectedDir, String actualDir, List<String> errors) {
  Set<String> jsonFiles(String root) => {
    if (Directory(root).existsSync())
      for (final f in Directory(
        root,
      ).listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.json')) p.relative(f.path, from: root),
  };
  final expected = jsonFiles(expectedDir);
  final actual = jsonFiles(actualDir);
  for (final f in actual.difference(expected)) {
    errors.add('--check: $f would be created (assets/content is stale)');
  }
  for (final f in expected.difference(actual)) {
    errors.add('--check: $f would be removed (assets/content is stale)');
  }
  for (final f in actual.intersection(expected)) {
    final a = File(p.join(actualDir, f)).readAsStringSync();
    final b = File(p.join(expectedDir, f)).readAsStringSync();
    if (a != b) {
      errors.add(
        '--check: $f differs from the committed version (run the pipeline)',
      );
    }
  }
}
