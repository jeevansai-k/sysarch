import 'reading_rule.dart';

/// One study day in the week strip.
class StreakDay {
  const StreakDay({
    required this.day,
    required this.active,
    required this.isToday,
  });

  /// Calendar date of the study day (midnight).
  final DateTime day;
  final bool active;
  final bool isToday;
}

class StreakSummary {
  const StreakSummary({
    required this.current,
    required this.best,
    required this.week,
    required this.activeToday,
  });

  static const empty = StreakSummary(
    current: 0,
    best: 0,
    week: [],
    activeToday: false,
  );

  /// Consecutive active study days ending today, or ending yesterday when
  /// today has no activity yet (the streak is still alive until 04:00).
  final int current;
  final int best;

  /// The last seven study days, oldest first, today last.
  final List<StreakDay> week;
  final bool activeToday;
}

/// Streaks over study days (plan.md §8.3). A day counts when the learner
/// did something meaningful: reviewed a card, read a section, answered a
/// quiz or finished an exercise. Days roll over at 04:00.
abstract final class StreakCalculator {
  /// Whether a day's counters make it an active study day.
  static bool isActive({
    int reviews = 0,
    int sectionsRead = 0,
    int quizAnswers = 0,
    int exercisesCompleted = 0,
  }) =>
      reviews > 0 ||
      sectionsRead > 0 ||
      quizAnswers > 0 ||
      exercisesCompleted > 0;

  /// [activeDayKeys] are `yyyy-MM-dd` study-day keys (see [studyDayKey]).
  static StreakSummary compute(Iterable<String> activeDayKeys, DateTime now) {
    final days = <DateTime>{for (final k in activeDayKeys) ?parseDayKey(k)};
    final today = studyDay(now);
    final activeToday = days.contains(today);

    var current = 0;
    var d = activeToday ? today : _addDays(today, -1);
    while (days.contains(d)) {
      current++;
      d = _addDays(d, -1);
    }

    var best = 0, run = 0;
    DateTime? prev;
    for (final day in days.toList()..sort()) {
      run = prev != null && _addDays(prev, 1) == day ? run + 1 : 1;
      if (run > best) best = run;
      prev = day;
    }

    final week = [
      for (var i = 6; i >= 0; i--)
        StreakDay(
          day: _addDays(today, -i),
          active: days.contains(_addDays(today, -i)),
          isToday: i == 0,
        ),
    ];
    return StreakSummary(
      current: current,
      best: best < current ? current : best,
      week: week,
      activeToday: activeToday,
    );
  }

  /// Parses a `yyyy-MM-dd` key into a local calendar date.
  static DateTime? parseDayKey(String key) {
    final p = key.split('-');
    if (p.length != 3) return null;
    final y = int.tryParse(p[0]),
        m = int.tryParse(p[1]),
        d = int.tryParse(p[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Calendar arithmetic that ignores DST (a "day" is never 23 or 25 hours).
  static DateTime _addDays(DateTime d, int n) =>
      DateTime(d.year, d.month, d.day + n);
}
