import 'dart:convert';
import 'dart:io';

import 'package:content_pipeline/content_pipeline.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  const dir = 'test/fixtures/course';

  Map<String, Object?> json(BuildResult r, String file) =>
      jsonDecode(r.files[file]!) as Map<String, Object?>;

  test('builds a course with checks, callouts, diagrams and cards', () {
    final r = buildCourse(dir);
    expect(r.problems, isEmpty);
    final topic = json(r, 'topics/what-a-cache-is.json');
    expect(topic['available'], isTrue);
    expect(topic['module'], 'caching-basics');
    expect(topic['code'], '1.1.1');
    final sections = (topic['sections'] as List).cast<Map>();
    expect(sections.map((s) => s['id']), [
      'what-a-cache-is.overview',
      'what-a-cache-is.how-a-cache-works',
      'what-a-cache-is.remember',
      'what-a-cache-is.go-deeper',
    ]);
    expect(sections.last['kind'], 'furtherReading');
    final types = [
      for (final b in (sections[1]['blocks'] as List).cast<Map>()) b['type'],
    ];
    expect(types, containsAll(['check', 'callout', 'diagram']));
    final check = (sections[1]['blocks'] as List).cast<Map>().firstWhere(
      (b) => b['type'] == 'check',
    );
    expect(check['style'], 'choice');
    expect(check['answer'], 0);
    // Links between lessons resolve to topic targets.
    final intro = jsonEncode(sections.first);
    expect(intro, contains('"kind":"topic","id":"eviction"'));
    // Not-yet-written lessons are listed but unavailable.
    expect(json(r, 'topics/eviction.json')['available'], isFalse);
    // Cards, quiz and exercise.
    final cards = json(r, 'cards/caching-basics.json')['cards'] as List;
    expect(cards, hasLength(3));
    final quiz = json(r, 'quizzes/caching-basics.json')['questions'] as List;
    expect(quiz, hasLength(6));
    final ex = json(r, 'exercises/caching-basics.json');
    expect(ex['id'], 'caching-basics-exercise');
    expect(((ex['steps'] as List).first as Map)['model'], isNotEmpty);
    final manifest = json(r, 'content_manifest.json');
    expect(manifest['schemaVersion'], 2);
    expect((manifest['counts'] as Map)['lessonsWritten'], 1);
    expect(r.report, contains('1 of 2 sections covered'));
  });

  test('output is deterministic', () {
    expect(buildCourse(dir).files, buildCourse(dir).files);
  });

  test('requireComplete flags unwritten lessons', () {
    final r = buildCourse(dir, requireComplete: true);
    expect(r.problems, contains('lesson 1.1.2 is not written'));
  });

  test('reports broken content', () {
    final tmp = Directory.systemTemp.createTempSync('course_bad');
    addTearDown(() => tmp.deleteSync(recursive: true));
    for (final f in Directory(
      dir,
    ).listSync(recursive: true).whereType<File>()) {
      final rel = p.relative(f.path, from: dir);
      File(p.join(tmp.path, rel))
        ..createSync(recursive: true)
        ..writeAsStringSync(f.readAsStringSync());
    }
    final lesson = File(
      p.join(tmp.path, 'lessons/1.1/1.1.1-what-a-cache-is.md'),
    );
    lesson.writeAsStringSync(
      lesson
          .readAsStringSync()
          .replaceFirst('lesson:1.1.2', 'lesson:9.9.9')
          .replaceFirst('- [c, k, read]', '- [c, zz, read]'),
    );
    File(p.join(tmp.path, 'coverage.yaml')).writeAsStringSync(
      File(
        p.join(tmp.path, 'coverage.yaml'),
      ).readAsStringSync().replaceFirst('"1.1.2", ', '"7.7.7", '),
    );
    final r = buildCourse(tmp.path);
    expect(r.problems.join('\n'), contains('edge to unknown node "zz"'));
    expect(
      r.problems.join('\n'),
      contains('coverage ddia: unknown lesson 7.7.7'),
    );
  });

  test('flags unquoted thousands separators in option lists', () {
    expect(
      splitOptionProblems('    options: [About 1,000, About 10,000]', 'm.yaml'),
      hasLength(1),
    );
    expect(
      splitOptionProblems('    options: ["About 1,000", \'2,000\']', 'm.yaml'),
      isEmpty,
    );
    expect(
      splitOptionProblems("options: [It isn't, 1, 2, 3]", 'm.yaml'),
      isEmpty,
    );
  });
}
