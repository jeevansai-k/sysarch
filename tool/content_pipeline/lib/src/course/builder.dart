import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../blocks.dart';
import '../slug.dart';
import 'lesson_parser.dart';
import 'model.dart';

const contentSchemaVersion = 2;

/// Minimums a written lesson must meet (quality gate).
const minLessonWords = 700;
const minLessonChecks = 2;
const minLessonCards = 3;
const minQuizQuestions = 6;

class BuildResult {
  BuildResult(this.files, this.report, this.problems);

  /// Relative path → file contents.
  final Map<String, String> files;
  final String report;
  final List<String> problems;
}

/// Builds the app's content assets from `content/`.
///
/// [requireComplete] fails the build when any lesson, module quiz or
/// exercise is not written yet (used before release).
BuildResult buildCourse(String contentDir, {bool requireComplete = false}) {
  final problems = <String>[];
  final course = Course.parse(
    File(p.join(contentDir, 'course.yaml')).readAsStringSync(),
  );
  final ctx = CourseContext(course);

  // Lessons ------------------------------------------------------------------
  final lessonDir = Directory(p.join(contentDir, 'lessons'));
  final known = <String>{};
  if (lessonDir.existsSync()) {
    for (final f in lessonDir.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.md')) continue;
      final code = p.basenameWithoutExtension(f.path).split('-').first;
      final lesson = course.byCode[code];
      if (lesson == null) {
        problems.add(
          '${p.relative(f.path, from: contentDir)}: no lesson $code',
        );
        continue;
      }
      if (!known.add(code)) problems.add('Two files for lesson $code');
      try {
        final text = f.readAsStringSync();
        problems.addAll(
          splitOptionProblems(text, p.relative(f.path, from: contentDir)),
        );
        lesson.content = parseLesson(lesson, text, ctx);
      } on FormatException catch (e) {
        final where = p.relative(f.path, from: contentDir);
        problems.add(
          e.message.startsWith('lesson ') ? e.message : '$where: $e',
        );
      }
    }
  }
  for (final l in course.lessons) {
    final c = l.content;
    if (c == null) {
      if (requireComplete) problems.add('lesson ${l.code} is not written');
      continue;
    }
    if (c.words < minLessonWords) {
      problems.add('lesson ${l.code}: ${c.words} words (< $minLessonWords)');
    }
    if (c.checks < minLessonChecks) {
      problems.add('lesson ${l.code}: ${c.checks} checks (< $minLessonChecks)');
    }
    if (c.cards.length < minLessonCards) {
      problems.add(
        'lesson ${l.code}: ${c.cards.length} cards (< $minLessonCards)',
      );
    }
    if (c.refs.isEmpty && l.module.refs != null) {
      problems.add('lesson ${l.code}: no "Go deeper" refs');
    }
  }

  // Modules ------------------------------------------------------------------
  final modules = <String, ModuleContent>{};
  final conv = CourseMarkdown(ctx);
  for (final m in course.modules) {
    final f = File(p.join(contentDir, 'modules', '${m.code}.yaml'));
    final anyWritten = m.lessons.any((l) => l.content != null);
    if (!f.existsSync()) {
      if (anyWritten || requireComplete) {
        problems.add('module ${m.code}: modules/${m.code}.yaml missing');
      }
      continue;
    }
    ctx.where = 'module ${m.code}';
    try {
      final text = f.readAsStringSync();
      problems.addAll(splitOptionProblems(text, 'modules/${m.code}.yaml'));
      final y = loadYaml(text) as YamlMap;
      final quiz = <QuizContent>[];
      for (final q in (y['quiz'] as YamlList? ?? YamlList()).cast<YamlMap>()) {
        final options = [for (final o in q['options'] as YamlList) '$o'];
        final answer = q['answer'];
        if (answer is! int || answer < 0 || answer >= options.length) {
          problems.add('module ${m.code}: quiz "${q['q']}" has a bad answer');
          continue;
        }
        String? lessonId;
        if (q['lesson'] != null) {
          final l = course.byCode['${q['lesson']}'];
          if (l == null || l.module != m) {
            problems.add(
              'module ${m.code}: quiz lesson ${q['lesson']} not in module',
            );
          }
          lessonId = l?.id;
        }
        quiz.add(
          QuizContent(
            prompt: conv.blocks('${q['q']}'),
            options: options,
            answer: answer,
            why: conv.blocks('${q['why'] ?? ''}'),
            lessonId: lessonId,
          ),
        );
      }
      if (quiz.length < minQuizQuestions) {
        problems.add(
          'module ${m.code}: ${quiz.length} quiz questions '
          '(< $minQuizQuestions)',
        );
      }
      ExerciseContent? exercise;
      final ex = y['exercise'] as YamlMap?;
      if (ex != null) {
        exercise = ExerciseContent(
          title: ex['title'] as String,
          problem: conv.blocks(ex['problem'] as String),
          steps: [
            for (final s in (ex['steps'] as YamlList).cast<YamlMap>())
              ExerciseStepContent(
                title: s['title'] as String,
                prompt: conv.blocks(s['prompt'] as String),
                model: conv.blocks(s['model'] as String),
              ),
          ],
          rubric: [for (final r in ex['rubric'] as YamlList) '$r'],
        );
      }
      if (m.exercise && exercise == null) {
        problems.add('module ${m.code}: design exercise missing');
      }
      modules[m.code] = ModuleContent(
        summary: conv.blocks((y['summary'] as String?) ?? ''),
        quiz: quiz,
        exercise: exercise,
      );
    } on Object catch (e) {
      problems.add('module ${m.code}: $e');
    }
  }
  problems.addAll(ctx.problems);

  // Coverage -----------------------------------------------------------------
  final coverageJson = <Json>[];
  final coverageReport = _checkCoverage(
    contentDir,
    course,
    problems,
    coverageJson,
  );

  // Glossary -----------------------------------------------------------------
  final glossary = <Json>[];
  final gf = File(p.join(contentDir, 'glossary.yaml'));
  if (gf.existsSync()) {
    final seen = <String>{};
    for (final g
        in (loadYaml(gf.readAsStringSync()) as YamlList).cast<YamlMap>()) {
      final term = g['term'] as String;
      final lesson = course.byCode['${g['lesson']}'];
      if (lesson == null) {
        problems.add('glossary "$term": unknown lesson ${g['lesson']}');
        continue;
      }
      final id = 'term-${idSlug(term)}';
      if (!seen.add(id)) problems.add('glossary: duplicate term "$term"');
      glossary.add({
        'id': id,
        'term': term,
        'definition': (g['definition'] as String).trim(),
        'section': '${lesson.id}.overview',
      });
    }
  }

  // Emit -----------------------------------------------------------------------
  final files = <String, String>{};
  const enc = JsonEncoder.withIndent(' ');
  void put(String path, Object json) => files[path] = '${enc.convert(json)}\n';

  put('tracks.json', [
    for (final part in course.parts)
      {
        'id': part.id,
        'code': part.code,
        'title': part.title,
        'icon': part.icon,
        'tint': part.tint,
        'summary': part.summary,
        'core': true,
        'order': part.order,
      },
  ]);
  put('course.json', {
    'modules': [
      for (final m in course.modules)
        {
          'id': m.id,
          'code': m.code,
          'part': m.part.id,
          'title': m.title,
          'refs': ?m.refs,
          'order': m.order,
          'exercise': modules[m.code]?.exercise != null,
          'quizSize': modules[m.code]?.quiz.length ?? 0,
          'summary': [
            for (final b in modules[m.code]?.summary ?? const <Block>[])
              b.toJson(),
          ],
          'lessons': [for (final l in m.lessons) l.id],
        },
    ],
  });
  for (final l in course.lessons) {
    final c = l.content;
    final words = c?.words ?? 0;
    put('topics/${l.id}.json', {
      'id': l.id,
      'code': l.code,
      'track': l.module.part.id,
      'module': l.module.id,
      'title': l.title,
      'summary': c?.summary ?? '',
      'core': l.core,
      'order': l.order,
      'available': c != null,
      'words': words,
      'estMinutes': c == null
          ? l.minutes
          : ((words / 200) + c.checks * 0.5).ceil().clamp(5, 40),
      'sourceUrl': '',
      'prereq': [
        for (final code in c?.prereq ?? const <String>[])
          ?course.byCode[code]?.id,
      ],
      'sections': [
        for (final (i, s) in (c?.sections ?? const <LessonSection>[]).indexed)
          {
            'id': s.id,
            'title': s.title,
            'level': s.level,
            'kind': s.kind,
            'order': i,
            'words': s.words,
            'blocks': [for (final b in s.blocks) b.toJson()],
          },
      ],
    });
  }
  for (final m in course.modules) {
    final cards = [
      for (final l in m.lessons)
        for (final (i, card) in (l.content?.cards ?? const []).indexed)
          {
            'id': 'card-${l.id}-${i + 1}',
            'deck': m.id,
            'origin': 'course',
            'topic': l.id,
            'order': l.order * 100 + i,
            'front': [for (final b in card.front) b.toJson()],
            'back': [for (final b in card.back) b.toJson()],
          },
    ];
    if (cards.isNotEmpty) {
      put('cards/${m.id}.json', {
        'deck': m.id,
        'title': m.title,
        'cards': cards,
      });
    }
    final mc = modules[m.code];
    if (mc == null) continue;
    if (mc.quiz.isNotEmpty) {
      put('quizzes/${m.id}.json', {
        'topic': m.id,
        'questions': [
          for (final (i, q) in mc.quiz.indexed)
            {
              'id': 'quiz-${m.id}-${i + 1}',
              'kind': 'choice',
              'origin': 'course',
              'prompt': [for (final b in q.prompt) b.toJson()],
              'options': q.options,
              'answer': q.answer,
              'explanation': [for (final b in q.why) b.toJson()],
              'lesson': ?q.lessonId,
            },
        ],
      });
    }
    final ex = mc.exercise;
    if (ex != null) {
      put('exercises/${m.id}.json', {
        'id': m.exerciseId,
        'kind': 'design',
        'title': ex.title,
        'order': m.order,
        'module': m.id,
        'relatedTopics': [for (final l in m.lessons) l.id],
        'sourceUrl': '',
        'problem': [for (final b in ex.problem) b.toJson()],
        'steps': [
          for (final (i, s) in ex.steps.indexed)
            {
              'id': '${m.exerciseId}.step-${i + 1}',
              'title': s.title,
              'blocks': [for (final b in s.prompt) b.toJson()],
              'model': [for (final b in s.model) b.toJson()],
            },
        ],
        'rubric': ex.rubric,
      });
    }
  }
  put('coverage.json', {'books': coverageJson});
  put('glossary.json', glossary);
  put('images.json', const <Object>[]);
  put('attribution.json', {
    'title': 'Sysarch course',
    'copyright': '© 2026 Sysarch. Original course material.',
    'license': 'All rights reserved',
    'changes': const <String>[],
    'notAffiliated':
        'Recommended reading: Designing Data-Intensive Applications (Martin '
        'Kleppmann), System Design Interview Vol. 1 and 2 (Alex Xu; Alex Xu '
        'and Sahn Lam), Software Engineering at Google (Titus Winters, Tom '
        'Manshreck and Hyrum Wright). Sysarch is not affiliated with these '
        'authors or their publishers; it refers to their books by chapter '
        'and page only.',
  });
  put('ids.json', {
    'parts': [for (final x in course.parts) x.id],
    'modules': [for (final x in course.modules) x.id],
    'lessons': [for (final x in course.lessons) x.id],
    'sections': [
      for (final l in course.lessons)
        for (final s in l.content?.sections ?? const <LessonSection>[]) s.id,
    ],
  });

  final names = files.keys.toList()..sort();
  final digest = sha256.convert(utf8.encode(names.map((n) => files[n]).join()));
  final written = course.lessons.where((l) => l.content != null).toList();
  put('content_manifest.json', {
    'schemaVersion': contentSchemaVersion,
    'contentVersion': digest.toString().substring(0, 16),
    'locale': 'en',
    'upstream': {'repo': 'sysarch-course', 'commit': '', 'commitDate': ''},
    'counts': {
      'parts': course.parts.length,
      'modules': course.modules.length,
      'lessons': course.lessons.length,
      'lessonsWritten': written.length,
      'words': written.fold(0, (n, l) => n + l.content!.words),
      'checks': written.fold(0, (n, l) => n + l.content!.checks),
      'cards': written.fold(0, (n, l) => n + l.content!.cards.length),
      'quizQuestions': modules.values.fold(0, (n, m) => n + m.quiz.length),
      'exercises': modules.values.where((m) => m.exercise != null).length,
      'glossary': glossary.length,
    },
    'files': names,
  });

  final report = StringBuffer()
    ..writeln('# Course build report')
    ..writeln()
    ..writeln(
      '- Lessons written: ${written.length} of ${course.lessons.length}',
    )
    ..writeln('- Words: ${written.fold(0, (n, l) => n + l.content!.words)}')
    ..writeln(
      '- Modules with quiz: '
      '${modules.values.where((m) => m.quiz.isNotEmpty).length} of '
      '${course.modules.length}',
    )
    ..writeln()
    ..writeln('## Parts')
    ..writeln();
  for (final part in course.parts) {
    final ls = part.modules.expand((m) => m.lessons);
    report.writeln(
      '- Part ${part.code} ${part.title}: '
      '${ls.where((l) => l.content != null).length}/${ls.length} lessons',
    );
  }
  report
    ..writeln()
    ..write(coverageReport);
  if (problems.isNotEmpty) {
    report
      ..writeln()
      ..writeln('## Problems')
      ..writeln();
    for (final x in problems) {
      report.writeln('- $x');
    }
  }
  return BuildResult(files, report.toString(), problems);
}

/// Checks `content/coverage.yaml`: every book section maps to lessons that
/// exist. Returns a per-book summary (sections covered by written lessons).
String _checkCoverage(
  String contentDir,
  Course course,
  List<String> problems,
  List<Json> out,
) {
  final f = File(p.join(contentDir, 'coverage.yaml'));
  if (!f.existsSync()) {
    problems.add('coverage.yaml missing');
    return '';
  }
  final y = loadYaml(f.readAsStringSync()) as YamlMap;
  final report = StringBuffer('## Book coverage\n\n');
  for (final MapEntry(key: key, value: book)
      in (y['books'] as YamlMap).entries) {
    var total = 0, written = 0;
    final chapters = <Json>[];
    for (final ch in (book['chapters'] as YamlList).cast<YamlMap>()) {
      final lessons = <String>{}, exercises = <String>{};
      var sections = 0;
      for (final s in (ch['sections'] as YamlList).cast<YamlList>()) {
        sections++;
        for (final id in (s[1] as YamlList).cast<String>()) {
          if (id.endsWith('.ex')) {
            final m = course.modulesByCode[id.substring(0, id.length - 3)];
            if (m != null) exercises.add(m.exerciseId);
          } else if (course.byCode[id] case final l?) {
            lessons.add(l.id);
          }
        }
        total++;
        final ids = (s[1] as YamlList).cast<String>();
        if (ids.isEmpty) problems.add('coverage $key ch${ch['n']}: "${s[0]}"');
        var ok = false;
        for (final id in ids) {
          if (id.endsWith('.ex')) {
            final m = course.modulesByCode[id.substring(0, id.length - 3)];
            if (m == null || !m.exercise) {
              problems.add('coverage $key: unknown exercise $id');
            } else if (m.lessons.every((l) => l.content != null)) {
              ok = true;
            }
          } else {
            final l = course.byCode[id];
            if (l == null) {
              problems.add('coverage $key: unknown lesson $id');
            } else if (l.content != null) {
              ok = true;
            }
          }
        }
        if (ok) written++;
      }
      chapters.add({
        'n': ch['n'],
        'title': ch['title'],
        'page': ?ch['page'],
        'sections': sections,
        'lessons': lessons.toList(),
        'exercises': exercises.toList(),
      });
    }
    out.add({'key': key, 'title': book['title'], 'chapters': chapters});
    report.writeln(
      '- ${book['title']}: $written of $total sections covered by written '
      'lessons (${total == 0 ? 0 : (written * 100 / total).round()}%)',
    );
  }
  return report.toString();
}

/// Writes [result] into [outDir], removing stale generated files.
void writeOutput(BuildResult result, String outDir) {
  final dir = Directory(outDir);
  for (final sub in ['topics', 'cards', 'quizzes', 'exercises', 'images']) {
    final d = Directory(p.join(outDir, sub));
    if (d.existsSync()) d.deleteSync(recursive: true);
  }
  for (final name in [
    'tracks.json',
    'course.json',
    'coverage.json',
    'glossary.json',
    'images.json',
    'attribution.json',
    'ids.json',
    'content_manifest.json',
  ]) {
    final f = File(p.join(outDir, name));
    if (f.existsSync()) f.deleteSync();
  }
  dir.createSync(recursive: true);
  // Asset folders must exist even before they have files (pubspec lists
  // them); a .gitkeep keeps them in git.
  for (final sub in ['topics', 'cards', 'quizzes', 'exercises']) {
    File(p.join(outDir, sub, '.gitkeep'))
      ..createSync(recursive: true)
      ..writeAsStringSync('');
  }
  for (final MapEntry(:key, :value) in result.files.entries) {
    final f = File(p.join(outDir, key));
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(value);
  }
}

/// Paths in [outDir] that differ from [result] (for `--check`).
List<String> diffOutput(BuildResult result, String outDir) {
  final diffs = <String>[];
  for (final MapEntry(:key, :value) in result.files.entries) {
    final f = File(p.join(outDir, key));
    if (!f.existsSync() || f.readAsStringSync() != value) diffs.add(key);
  }
  for (final sub in ['topics', 'cards', 'quizzes', 'exercises']) {
    final d = Directory(p.join(outDir, sub));
    if (!d.existsSync()) continue;
    for (final f in d.listSync().whereType<File>()) {
      if (p.basename(f.path) == '.gitkeep') continue;
      final rel = p.relative(f.path, from: outDir).replaceAll(r'\', '/');
      if (!result.files.containsKey(rel)) diffs.add('$rel (stale)');
    }
  }
  return diffs;
}

/// Unquoted numbers with thousands separators inside a YAML flow list, such
/// as `options: [About 1,000, About 10,000]`, are silently split on the
/// commas. Report them so the author quotes the options.
List<String> splitOptionProblems(String text, String where) {
  final out = <String>[];
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!RegExp(r'^\s*options:\s*\[').hasMatch(line)) continue;
    // Drop quoted items: "…" anywhere, '…' only where an item starts (so
    // apostrophes in words like "isn't" are left alone).
    final unquoted = line
        .replaceAll(RegExp(r'"[^"]*"'), '')
        .replaceAll(RegExp(r"(?<=[\[,]\s*)'[^']*'"), '');
    if (RegExp(r'\d,\d').hasMatch(unquoted)) {
      out.add(
        '$where:${i + 1}: quote options that contain "1,000"-style '
        'numbers; YAML splits them on the comma',
      );
    }
  }
  return out;
}
