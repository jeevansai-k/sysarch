import 'reading_rule.dart';

enum ReminderKind { review, study }

/// The one pending study reminder.
class PlannedReminder {
  const PlannedReminder({
    required this.at,
    required this.kind,
    required this.dueCards,
  });

  /// Local wall-clock time to notify.
  final DateTime at;
  final ReminderKind kind;

  /// Cards due by [at] (0 for a study reminder).
  final int dueCards;

  /// Same estimate as Today's review card (~24 s a card).
  int get minutes => (dueCards * 0.4).ceil();

  String get title => switch (kind) {
    ReminderKind.review => 'Time to review',
    ReminderKind.study => 'Time to study',
  };

  String get body => switch (kind) {
    ReminderKind.review =>
      '${dueCards == 1 ? '1 card' : '$dueCards cards'} due, about '
          '${minutes == 1 ? '1 minute' : '$minutes minutes'}',
    ReminderKind.study => 'Keep your streak going with a lesson or a review.',
  };

  /// Where tapping the notification goes.
  String get route => kind == ReminderKind.review ? '/review' : '/today';

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder &&
      other.at == at &&
      other.kind == kind &&
      other.dueCards == dueCards;

  @override
  int get hashCode => Object.hash(at, kind, dueCards);

  @override
  String toString() => 'PlannedReminder($at, $kind, $dueCards)';
}

/// Picks the next reminder (plan.md §8.4).
///
/// The first reminder slot (the daily time on each calendar day) that is
/// still in the future gets a review reminder when cards are due by then.
/// Otherwise it gets a study reminder, except today's slot when the learner
/// has already studied today; then the next day's slot is used.
abstract final class ReminderPlanner {
  static PlannedReminder plan({
    required DateTime now,
    required int reminderMinutes,
    required List<DateTime> dueTimes,
    required bool studiedToday,
  }) {
    final minutes = reminderMinutes.clamp(0, 24 * 60 - 1);
    final h = minutes ~/ 60, m = minutes % 60;
    for (var i = 0; ; i++) {
      // Constructed from calendar fields so DST never shifts the hour.
      final at = DateTime(now.year, now.month, now.day + i, h, m);
      if (!at.isAfter(now)) continue;
      final due = dueTimes.where((t) => !t.isAfter(at)).length;
      if (due > 0) {
        return PlannedReminder(
          at: at,
          kind: ReminderKind.review,
          dueCards: due,
        );
      }
      if (studiedToday && studyDay(at) == studyDay(now)) continue;
      return PlannedReminder(at: at, kind: ReminderKind.study, dueCards: 0);
    }
  }

  /// The next [days] reminders, one per day, starting with [plan]. Later
  /// days are scheduled too, so reminders keep coming even if the app is
  /// not opened (it re-plans whenever it runs). Each counts the cards due by
  /// its own time; days with none get a study reminder.
  static List<PlannedReminder> planAhead({
    required DateTime now,
    required int reminderMinutes,
    required List<DateTime> dueTimes,
    required bool studiedToday,
    int days = 7,
  }) {
    final first = plan(
      now: now,
      reminderMinutes: reminderMinutes,
      dueTimes: dueTimes,
      studiedToday: studiedToday,
    );
    // From the setting, not first.at: a DST gap may have shifted that one.
    final minutes = reminderMinutes.clamp(0, 24 * 60 - 1);
    final out = [first];
    for (var i = 1; i < days; i++) {
      final at = DateTime(
        first.at.year,
        first.at.month,
        first.at.day + i,
        minutes ~/ 60,
        minutes % 60,
      );
      final due = dueTimes.where((t) => !t.isAfter(at)).length;
      out.add(
        PlannedReminder(
          at: at,
          kind: due > 0 ? ReminderKind.review : ReminderKind.study,
          dueCards: due,
        ),
      );
    }
    return out;
  }
}
