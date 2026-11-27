/// When does a section count as read? (plan.md §8.2)
///
/// A section is read once its last block has been on screen **and** the
/// reader spent at least `min(60 s, 30% of reading time at 200 wpm)` in it.
/// Opening a section alone never counts.
abstract final class ReadingRule {
  static const wordsPerMinute = 200;
  static const maxRequiredSeconds = 60.0;
  static const fraction = 0.30;

  static double requiredSeconds(int words) {
    if (words <= 0) return 0;
    final readingSeconds = words / wordsPerMinute * 60;
    final need = readingSeconds * fraction;
    return need > maxRequiredSeconds ? maxRequiredSeconds : need;
  }

  static bool isRead({
    required int words,
    required bool endSeen,
    required double secondsSpent,
  }) {
    if (!endSeen) return false;
    return secondsSpent >= requiredSeconds(words);
  }
}

/// Study day with a 04:00 rollover (shared by SRS, streaks and reminders).
DateTime studyDay(DateTime local) {
  final shifted = local.subtract(const Duration(hours: 4));
  return DateTime(shifted.year, shifted.month, shifted.day);
}

String studyDayKey(DateTime local) {
  final d = studyDay(local);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}
