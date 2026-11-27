import 'package:flutter/foundation.dart';

/// Topic status (plan.md §8.2).
enum TopicStatus { notStarted, inProgress, completed }

/// The facts progress is computed from. A component is "missing" (null)
/// when the topic simply does not have it; weights are then renormalized.
@immutable
class TopicProgressInput {
  const TopicProgressInput({
    required this.sectionsTotal,
    required this.sectionsRead,
    this.cardScores,
    this.quizBest,
    this.exercisesTotal = 0,
    this.exercisesCompleted = 0,
    this.hasActivity = false,
  });

  final int sectionsTotal;
  final int sectionsRead;

  /// Per-card scores: 0 unseen, 0.5 seen with interval < 21 d, 1 mature.
  /// Null when the topic has no cards.
  final List<double>? cardScores;

  /// Best quiz score 0–1; null when the topic has no quiz or no attempt yet
  /// is still a 0 score if [hasQuiz]. Use [TopicProgressInput.quiz].
  final ({bool exists, double best})? quizBest;

  final int exercisesTotal;
  final int exercisesCompleted;

  /// Any user activity at all (used for Not started vs In progress).
  final bool hasActivity;
}

@immutable
class TopicProgress {
  const TopicProgress({
    required this.value,
    required this.status,
    required this.lessons,
  });

  /// 0–1 weighted progress.
  final double value;
  final TopicStatus status;

  /// 0–1 lesson component (sections read / total).
  final double lessons;

  int get percent => (value * 100).floor();

  static const empty = TopicProgress(
    value: 0,
    status: TopicStatus.notStarted,
    lessons: 0,
  );
}

/// Pure progress maths. Weights: lessons .40 · cards .30 · quiz .20 ·
/// exercises .10, renormalized over the components a topic actually has.
abstract final class ProgressCalculator {
  static const lessonWeight = 0.40;
  static const cardWeight = 0.30;
  static const quizWeight = 0.20;
  static const exerciseWeight = 0.10;
  static const completeThreshold = 0.90;
  static const quizPassThreshold = 0.70;
  static const matureIntervalDays = 21.0;

  static double cardScore({required bool seen, required double intervalDays}) {
    if (!seen) return 0;
    return intervalDays >= matureIntervalDays ? 1 : 0.5;
  }

  static TopicProgress topic(TopicProgressInput i) {
    var weighted = 0.0;
    var weights = 0.0;
    final lessons = i.sectionsTotal == 0
        ? 0.0
        : (i.sectionsRead / i.sectionsTotal).clamp(0.0, 1.0);
    if (i.sectionsTotal > 0) {
      weighted += lessonWeight * lessons;
      weights += lessonWeight;
    }
    final cards = i.cardScores;
    if (cards != null && cards.isNotEmpty) {
      weighted += cardWeight * (cards.reduce((a, b) => a + b) / cards.length);
      weights += cardWeight;
    }
    final quiz = i.quizBest;
    if (quiz != null && quiz.exists) {
      weighted += quizWeight * quiz.best.clamp(0.0, 1.0);
      weights += quizWeight;
    }
    if (i.exercisesTotal > 0) {
      weighted +=
          exerciseWeight *
          (i.exercisesCompleted / i.exercisesTotal).clamp(0.0, 1.0);
      weights += exerciseWeight;
    }
    final value = weights == 0 ? 0.0 : weighted / weights;
    final allRead = i.sectionsTotal == 0 || i.sectionsRead >= i.sectionsTotal;
    final quizOk =
        quiz == null || !quiz.exists || quiz.best >= quizPassThreshold;
    final status = value >= completeThreshold && allRead && quizOk
        ? TopicStatus.completed
        : (i.hasActivity || value > 0
              ? TopicStatus.inProgress
              : TopicStatus.notStarted);
    return TopicProgress(value: value, status: status, lessons: lessons);
  }

  /// Overall progress: mean over core topics.
  static double overall(Iterable<TopicProgress> coreTopics) {
    final list = coreTopics.toList();
    if (list.isEmpty) return 0;
    return list.fold(0.0, (a, p) => a + p.value) / list.length;
  }
}
