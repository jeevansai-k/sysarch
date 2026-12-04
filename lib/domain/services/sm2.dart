import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'reading_rule.dart' show studyDay, studyDayKey;

enum Rating { again, hard, good, easy }

enum CardPhase {
  /// Never reviewed.
  fresh,
  learning,
  review,
  relearning;

  static CardPhase parse(String s) => switch (s) {
    'learning' => learning,
    'review' => review,
    'relearning' => relearning,
    _ => fresh,
  };

  /// Name stored in the database (`new` for [fresh]).
  String get dbName => this == fresh ? 'new' : name;
}

/// A card's scheduling state.
@immutable
class CardSchedule {
  const CardSchedule({
    this.phase = CardPhase.fresh,
    this.intervalDays = 0,
    this.ease = Sm2Scheduler.startEase,
    this.repetitions = 0,
    this.lapses = 0,
    this.dueAt,
  });
  final CardPhase phase;
  final double intervalDays;
  final double ease;
  final int repetitions;
  final int lapses;
  final DateTime? dueAt;

  static const fresh = CardSchedule();

  @override
  bool operator ==(Object other) =>
      other is CardSchedule &&
      other.phase == phase &&
      other.intervalDays == intervalDays &&
      other.ease == ease &&
      other.repetitions == repetitions &&
      other.lapses == lapses &&
      other.dueAt == dueAt;

  @override
  int get hashCode =>
      Object.hash(phase, intervalDays, ease, repetitions, lapses, dueAt);

  @override
  String toString() =>
      'CardSchedule($phase, ${intervalDays}d, ease $ease, reps $repetitions, '
      'lapses $lapses, due $dueAt)';
}

/// Four-button SM-2, Anki style (plan.md §8.1).
abstract final class Sm2Scheduler {
  static const startEase = 2.5;
  static const minEase = 1.3;
  static const maxIntervalDays = 365.0;
  static const relearnMinutes = 10;
  static const fuzzAboveDays = 7.0;
  static const fuzz = 0.05;

  /// Next state after [rating] at [now]. [cardId] seeds the interval fuzz.
  static CardSchedule rate(
    CardSchedule s,
    Rating rating,
    DateTime now, {
    String cardId = '',
  }) {
    switch (s.phase) {
      case CardPhase.fresh || CardPhase.learning:
        switch (rating) {
          case Rating.again:
            return CardSchedule(
              phase: CardPhase.learning,
              ease: s.ease,
              lapses: s.lapses,
              dueAt: now.add(const Duration(minutes: relearnMinutes)),
            );
          case Rating.hard:
            return _graduate(s, 1, s.ease, 1, now);
          case Rating.good:
            return _graduate(s, 1, s.ease, 1, now);
          case Rating.easy:
            return _graduate(s, 4, s.ease, 1, now);
        }
      case CardPhase.relearning:
        if (rating == Rating.again) {
          return CardSchedule(
            phase: CardPhase.relearning,
            ease: s.ease,
            lapses: s.lapses,
            intervalDays: s.intervalDays,
            dueAt: now.add(const Duration(minutes: relearnMinutes)),
          );
        }
        return _graduate(s, 1, s.ease, 1, now);
      case CardPhase.review:
        switch (rating) {
          case Rating.again:
            return CardSchedule(
              phase: CardPhase.relearning,
              ease: math.max(minEase, s.ease - 0.20),
              lapses: s.lapses + 1,
              intervalDays: 1,
              dueAt: now.add(const Duration(minutes: relearnMinutes)),
            );
          case Rating.hard:
            final ease = math.max(minEase, s.ease - 0.15);
            final days = math.max(s.intervalDays * 1.2, s.intervalDays + 1);
            return _review(s, days, ease, now, cardId);
          case Rating.good:
            final days = s.repetitions <= 1 ? 6.0 : s.intervalDays * s.ease;
            return _review(
              s,
              math.max(days, s.intervalDays + 1),
              s.ease,
              now,
              cardId,
            );
          case Rating.easy:
            final base = s.repetitions <= 1 ? 6.0 : s.intervalDays * s.ease;
            return _review(
              s,
              math.max(base * 1.3, s.intervalDays + 2),
              s.ease + 0.15,
              now,
              cardId,
            );
        }
    }
  }

  static CardSchedule _graduate(
    CardSchedule s,
    double days,
    double ease,
    int reps,
    DateTime now,
  ) => CardSchedule(
    phase: CardPhase.review,
    intervalDays: days,
    ease: ease,
    repetitions: reps,
    lapses: s.lapses,
    dueAt: dueAfterDays(now, days),
  );

  static CardSchedule _review(
    CardSchedule s,
    double days,
    double ease,
    DateTime now,
    String cardId,
  ) {
    var d = math.min(days, maxIntervalDays);
    if (d > fuzzAboveDays && cardId.isNotEmpty) {
      final seed = '$cardId|${studyDayKey(now)}'.hashCode;
      final f = 1 + (math.Random(seed).nextDouble() * 2 - 1) * fuzz;
      d = math.min((d * f).roundToDouble(), maxIntervalDays);
    }
    d = d.roundToDouble();
    return CardSchedule(
      phase: CardPhase.review,
      intervalDays: d,
      ease: ease,
      repetitions: s.repetitions + 1,
      lapses: s.lapses,
      dueAt: dueAfterDays(now, d),
    );
  }

  /// Start (04:00) of the study day [days] after the one containing [now].
  static DateTime dueAfterDays(DateTime now, double days) {
    final day = studyDay(now);
    return DateTime(day.year, day.month, day.day + days.round(), 4);
  }

  /// Short label for the interval a rating would give: "<10m", "1d", "3w",
  /// "2mo", "1.2y".
  static String preview(CardSchedule s, Rating r, DateTime now) {
    final next = rate(s, r, now);
    final due = next.dueAt!;
    final minutes = due.difference(now).inMinutes;
    if (minutes < 60) return '<${relearnMinutes}m';
    final days = next.intervalDays.round();
    if (days < 14) return '${days}d';
    if (days < 60) return '${(days / 7).round()}w';
    if (days < 365) return '${(days / 30).round()}mo';
    return '${(days / 365).toStringAsFixed(1)}y';
  }
}
