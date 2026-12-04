import 'package:flutter/foundation.dart';

import 'blocks.dart';

enum SectionKind {
  lesson,
  tradeoffs,
  furtherReading;

  static SectionKind parse(String s) => switch (s) {
    'tradeoffs' => SectionKind.tradeoffs,
    'furtherReading' => SectionKind.furtherReading,
    _ => SectionKind.lesson,
  };
}

/// A course part ("track" in the database).
@immutable
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.icon,
    required this.tint,
    required this.isCore,
    required this.order,
    this.code = '',
    this.summary = '',
  });
  final String id;
  final String title;
  final String icon;
  final String tint;
  final bool isCore;
  final int order;

  /// Part number as shown ("3").
  final String code;
  final String summary;
}

/// A course module: lessons, a quiz, maybe a guided design exercise.
@immutable
class CourseModule {
  const CourseModule({
    required this.id,
    required this.code,
    required this.trackId,
    required this.title,
    required this.order,
    required this.hasExercise,
    required this.quizSize,
    required this.summary,
    required this.lessonIds,
    this.refs,
  });
  final String id;

  /// Module number as shown ("3.1").
  final String code;
  final String trackId;
  final String title;
  final int order;
  final bool hasExercise;
  final int quizSize;
  final List<ContentBlock> summary;
  final List<String> lessonIds;

  /// Book references for the whole module ("DDIA ch. 5, pp. 151–197").
  final String? refs;

  bool get hasQuiz => quizSize > 0;
}

@immutable
class TopicSummary {
  const TopicSummary({
    required this.id,
    required this.trackId,
    required this.title,
    required this.summary,
    required this.isCore,
    required this.order,
    required this.estMinutes,
    required this.sectionCount,
    this.code = '',
    this.moduleId = '',
    this.available = true,
  });
  final String id;
  final String trackId;
  final String title;
  final String summary;

  /// Part of the interview track.
  final bool isCore;
  final int order;
  final int estMinutes;
  final int sectionCount;

  /// Lesson number as shown ("3.1.4").
  final String code;
  final String moduleId;

  /// False while the lesson is still being written.
  final bool available;
}

@immutable
class Section {
  const Section({
    required this.id,
    required this.topicId,
    required this.title,
    required this.level,
    required this.kind,
    required this.words,
    required this.blocks,
    this.parentId,
  });
  final String id;
  final String topicId;
  final String title;

  /// 0 = overview, 1 = top-level section, 2+ = nested.
  final int level;
  final SectionKind kind;
  final int words;
  final String? parentId;
  final List<ContentBlock> blocks;

  /// Whether this section counts towards lesson progress (plan.md §8.2).
  bool get countsForProgress => kind != SectionKind.furtherReading && words > 0;
}

@immutable
class TopicDetail {
  const TopicDetail({
    required this.summary,
    required this.track,
    required this.sections,
    required this.sourceUrl,
    this.module,
    this.prereq = const [],
  });
  final TopicSummary summary;
  final Track track;
  final List<Section> sections;
  final String sourceUrl;
  final CourseModule? module;

  /// Lessons this one builds on (id, code, title).
  final List<({String id, String code, String title})> prereq;

  String get id => summary.id;
  String get title => summary.title;
}

@immutable
class ImageMeta {
  const ImageMeta({
    required this.id,
    required this.file,
    required this.width,
    required this.height,
    required this.avgColor,
  });
  final String id;
  final String file;
  final int width;
  final int height;

  /// 0xAARRGGBB.
  final int avgColor;

  String get assetPath => 'assets/content/$file';
  double get aspectRatio => height == 0 ? 4 / 3 : width / height;
}

@immutable
class ContentInfo {
  const ContentInfo({
    required this.contentVersion,
    required this.upstreamCommit,
    required this.upstreamDate,
  });
  final String contentVersion;
  final String upstreamCommit;
  final String upstreamDate;
}

int parseHexColor(String hex) {
  final h = hex.replaceFirst('#', '');
  return 0xFF000000 | int.parse(h.length == 6 ? h : '808080', radix: 16);
}

/// One multiple-choice question of a module quiz or exam.
@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.moduleId,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explanation,
    this.lessonId,
  });
  final String id;
  final String moduleId;
  final List<ContentBlock> prompt;
  final List<String> options;
  final int answer;
  final List<ContentBlock> explanation;

  /// The lesson that teaches this, for "revisit" suggestions.
  final String? lessonId;
}

/// A guided design exercise (4 steps, model answers, rubric).
@immutable
class DesignExercise {
  const DesignExercise({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.problem,
    required this.steps,
    required this.rubric,
  });
  final String id;
  final String moduleId;
  final String title;
  final List<ContentBlock> problem;
  final List<ExerciseStep> steps;
  final List<String> rubric;
}

@immutable
class ExerciseStep {
  const ExerciseStep({
    required this.id,
    required this.title,
    required this.prompt,
    required this.model,
  });
  final String id;
  final String title;
  final List<ContentBlock> prompt;
  final List<ContentBlock> model;
}
