import 'package:flutter/foundation.dart';

import '../models/content.dart';

enum CourseStatus { notStarted, inProgress, completed }

/// Progress through one module.
@immutable
class ModuleProgress {
  const ModuleProgress({
    required this.lessonsTotal,
    required this.lessonsAvailable,
    required this.lessonsDone,
    required this.quizBest,
    required this.hasQuiz,
    required this.hasExercise,
    required this.exerciseDone,
    required this.started,
  });
  final int lessonsTotal;
  final int lessonsAvailable;
  final int lessonsDone;

  /// Best quiz score 0–1, or null when not attempted.
  final double? quizBest;
  final bool hasQuiz;
  final bool hasExercise;
  final bool exerciseDone;
  final bool started;

  static const quizPass = 0.7;
  bool get quizPassed => (quizBest ?? 0) >= quizPass;

  /// Weighted 0–1: lessons .60 · quiz .25 · exercise .15, renormalized over
  /// the parts this module has.
  double get value {
    var w = 0.6, v = lessonsTotal == 0 ? 0.0 : 0.6 * lessonsDone / lessonsTotal;
    if (hasQuiz) {
      w += 0.25;
      v += 0.25 * (quizBest ?? 0).clamp(0, 1);
    }
    if (hasExercise) {
      w += 0.15;
      if (exerciseDone) v += 0.15;
    }
    return w == 0 ? 0 : v / w;
  }

  CourseStatus get status {
    final complete =
        lessonsTotal > 0 &&
        lessonsDone == lessonsTotal &&
        (!hasQuiz || quizPassed) &&
        (!hasExercise || exerciseDone);
    if (complete) return CourseStatus.completed;
    return started || lessonsDone > 0 || quizBest != null
        ? CourseStatus.inProgress
        : CourseStatus.notStarted;
  }
}

/// The whole course with the learner's progress (pure; built by providers).
class CourseOverview {
  CourseOverview({
    required this.parts,
    required this.modules,
    required List<TopicSummary> lessons,
    required this.lessonSections,
    required this.readSections,
    required this.quizBest,
    required this.exerciseStatus,
  }) : lessons = [...lessons]..sort((a, b) => a.order.compareTo(b.order)) {
    for (final l in this.lessons) {
      lessonById[l.id] = l;
    }
    for (final m in modules) {
      moduleById[m.id] = m;
    }
  }

  final List<Track> parts;
  final List<CourseModule> modules;

  /// Every lesson in course order (written or not).
  final List<TopicSummary> lessons;

  /// Lesson ID → section IDs that count for progress.
  final Map<String, List<String>> lessonSections;
  final Set<String> readSections;

  /// Quiz/exam key → best score.
  final Map<String, double> quizBest;

  /// Exercise ID → status.
  final Map<String, String> exerciseStatus;

  final lessonById = <String, TopicSummary>{};
  final moduleById = <String, CourseModule>{};

  Iterable<CourseModule> modulesOf(String partId) =>
      modules.where((m) => m.trackId == partId);

  List<TopicSummary> lessonsOf(CourseModule m) => [
    for (final id in m.lessonIds) ?lessonById[id],
  ];

  /// Sections read / total for a lesson (0–1).
  double lessonValue(String lessonId) {
    final ids = lessonSections[lessonId] ?? const [];
    if (ids.isEmpty) return 0;
    return ids.where(readSections.contains).length / ids.length;
  }

  bool lessonDone(String lessonId) {
    final ids = lessonSections[lessonId] ?? const [];
    return ids.isNotEmpty && ids.every(readSections.contains);
  }

  bool lessonStarted(String lessonId) =>
      (lessonSections[lessonId] ?? const []).any(readSections.contains);

  String exerciseIdOf(CourseModule m) => '${m.id}-exercise';

  ModuleProgress moduleProgress(CourseModule m) {
    final ls = lessonsOf(m);
    return ModuleProgress(
      lessonsTotal: ls.length,
      lessonsAvailable: ls.where((l) => l.available).length,
      lessonsDone: ls.where((l) => lessonDone(l.id)).length,
      quizBest: quizBest[m.id],
      hasQuiz: m.hasQuiz,
      hasExercise: m.hasExercise,
      exerciseDone: exerciseStatus[exerciseIdOf(m)] == 'completed',
      started:
          ls.any((l) => lessonStarted(l.id)) ||
          exerciseStatus.containsKey(exerciseIdOf(m)),
    );
  }

  int get lessonsDone => lessons.where((l) => lessonDone(l.id)).length;
  int get lessonsAvailable => lessons.where((l) => l.available).length;

  /// Course completion: finished lessons / all lessons.
  double get overall => lessons.isEmpty ? 0 : lessonsDone / lessons.length;

  ({int done, int total}) partLessons(String partId) {
    var done = 0, total = 0;
    for (final m in modulesOf(partId)) {
      for (final l in lessonsOf(m)) {
        total++;
        if (lessonDone(l.id)) done++;
      }
    }
    return (done: done, total: total);
  }

  /// The next lesson to study: the first written, unfinished lesson in
  /// course order (optionally restricted to [path]).
  TopicSummary? nextLesson({bool Function(TopicSummary)? path}) {
    for (final l in lessons) {
      if (!l.available || lessonDone(l.id)) continue;
      if (path != null && !path(l)) continue;
      return l;
    }
    return null;
  }

  CourseModule? moduleOfLesson(String lessonId) {
    final l = lessonById[lessonId];
    return l == null ? null : moduleById[l.moduleId];
  }

  /// Next lesson after [lessonId] in course order (written or not).
  TopicSummary? lessonAfter(String lessonId) {
    final i = lessons.indexWhere((l) => l.id == lessonId);
    return i < 0 || i + 1 >= lessons.length ? null : lessons[i + 1];
  }

  /// Minutes of written-but-unfinished lessons (for pacing).
  int get minutesLeft => lessons
      .where((l) => !lessonDone(l.id))
      .fold(0, (n, l) => n + l.estMinutes);
}
