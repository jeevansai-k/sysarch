import 'package:yaml/yaml.dart';

import '../blocks.dart';

/// Course structure from `content/course.yaml`.
class CoursePart {
  CoursePart({
    required this.code,
    required this.id,
    required this.title,
    required this.icon,
    required this.tint,
    required this.summary,
    required this.order,
  });
  final String code;
  final String id;
  final String title;
  final String icon;
  final String tint;
  final String summary;
  final int order;
  final modules = <CourseModule>[];
}

class CourseModule {
  CourseModule({
    required this.code,
    required this.id,
    required this.part,
    required this.title,
    required this.order,
    this.refs,
    this.exercise = false,
  });
  final String code;
  final String id;
  final CoursePart part;
  final String title;
  final int order;
  final String? refs;
  final bool exercise;
  final lessons = <CourseLesson>[];

  String get exerciseCode => '$code.ex';
  String get exerciseId => '$id-exercise';
}

class CourseLesson {
  CourseLesson({
    required this.code,
    required this.id,
    required this.module,
    required this.title,
    required this.minutes,
    required this.core,
    required this.order,
  });
  final String code;
  final String id;
  final CourseModule module;
  final String title;
  final int minutes;
  final bool core;

  /// Position in the whole course (0-based).
  final int order;

  /// Filled in when the lesson file exists.
  LessonContent? content;
}

class Course {
  final parts = <CoursePart>[];
  final byCode = <String, CourseLesson>{};
  final byId = <String, CourseLesson>{};
  final modulesByCode = <String, CourseModule>{};

  Iterable<CourseModule> get modules => parts.expand((p) => p.modules);
  Iterable<CourseLesson> get lessons => modules.expand((m) => m.lessons);

  /// Parses course.yaml; throws [FormatException] on structural errors.
  static Course parse(String yamlText) {
    final doc = loadYaml(yamlText) as YamlMap;
    final c = Course();
    var order = 0;
    final ids = <String>{};
    void uniqueId(String id, String where) {
      if (!RegExp(r'^[a-z0-9][a-z0-9-]*$').hasMatch(id)) {
        throw FormatException('Bad id "$id" at $where');
      }
      if (!ids.add(id)) throw FormatException('Duplicate id "$id" at $where');
    }

    final parts = doc['parts'] as YamlList;
    for (var pi = 0; pi < parts.length; pi++) {
      final p = parts[pi] as YamlMap;
      final part = CoursePart(
        code: '${p['code']}',
        id: p['id'] as String,
        title: p['title'] as String,
        icon: p['icon'] as String,
        tint: p['tint'] as String,
        summary: p['summary'] as String,
        order: pi,
      );
      uniqueId(part.id, 'part ${part.code}');
      c.parts.add(part);
      final modules = p['modules'] as YamlList;
      for (var mi = 0; mi < modules.length; mi++) {
        final m = modules[mi] as YamlMap;
        final module = CourseModule(
          code: '${m['code']}',
          id: m['id'] as String,
          part: part,
          title: m['title'] as String,
          order: c.modulesByCode.length,
          refs: m['refs'] as String?,
          exercise: m['exercise'] == true,
        );
        if (!module.code.startsWith('${part.code}.')) {
          throw FormatException(
            'Module ${module.code} not in part ${part.code}',
          );
        }
        uniqueId(module.id, 'module ${module.code}');
        part.modules.add(module);
        c.modulesByCode[module.code] = module;
        final lessons = m['lessons'] as YamlList;
        for (final l in lessons.cast<YamlMap>()) {
          final lesson = CourseLesson(
            code: '${l['code']}',
            id: l['id'] as String,
            module: module,
            title: l['title'] as String,
            minutes: (l['minutes'] as int?) ?? 15,
            core: l['core'] == true,
            order: order++,
          );
          if (!lesson.code.startsWith('${module.code}.')) {
            throw FormatException(
              'Lesson ${lesson.code} not in module ${module.code}',
            );
          }
          uniqueId(lesson.id, 'lesson ${lesson.code}');
          if (c.byCode.containsKey(lesson.code)) {
            throw FormatException('Duplicate lesson code ${lesson.code}');
          }
          module.lessons.add(lesson);
          c.byCode[lesson.code] = lesson;
          c.byId[lesson.id] = lesson;
        }
      }
    }
    return c;
  }
}

/// A parsed lesson file.
class LessonContent {
  LessonContent({
    required this.summary,
    required this.prereq,
    required this.refs,
    required this.sections,
    required this.cards,
  });
  final String summary;

  /// Lesson codes this lesson builds on.
  final List<String> prereq;

  /// "Go deeper" references (book, chapter, pages, section).
  final List<String> refs;
  final List<LessonSection> sections;
  final List<CardContent> cards;

  int get words => sections.fold(0, (n, s) => n + s.words);
  int get checks => sections.fold(
    0,
    (n, s) => n + walkBlocks(s.blocks).whereType<CheckBlock>().length,
  );
}

class LessonSection {
  LessonSection({
    required this.id,
    required this.title,
    required this.level,
    required this.kind,
    required this.blocks,
  });
  final String id;
  final String title;
  final int level;

  /// lesson | furtherReading
  final String kind;
  final List<Block> blocks;

  int get words => wordCount(walkSpans(blocks).map((s) => s.text).join(' '));
}

class CardContent {
  CardContent({required this.front, required this.back});
  final List<Block> front;
  final List<Block> back;
}

/// Module extras from `content/modules/<code>.yaml`.
class ModuleContent {
  ModuleContent({required this.summary, required this.quiz, this.exercise});
  final List<Block> summary;
  final List<QuizContent> quiz;
  final ExerciseContent? exercise;
}

class QuizContent {
  QuizContent({
    required this.prompt,
    required this.options,
    required this.answer,
    required this.why,
    this.lessonId,
  });
  final List<Block> prompt;
  final List<String> options;
  final int answer;
  final List<Block> why;

  /// The lesson that teaches this question.
  final String? lessonId;
}

class ExerciseContent {
  ExerciseContent({
    required this.title,
    required this.problem,
    required this.steps,
    required this.rubric,
  });
  final String title;
  final List<Block> problem;
  final List<ExerciseStepContent> steps;
  final List<String> rubric;
}

class ExerciseStepContent {
  ExerciseStepContent({
    required this.title,
    required this.prompt,
    required this.model,
  });
  final String title;
  final List<Block> prompt;
  final List<Block> model;
}
