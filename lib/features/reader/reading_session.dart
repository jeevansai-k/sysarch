import '../../domain/services/reading_rule.dart';

/// Pure bookkeeping for automatic "read" detection (plan.md §8.2).
///
/// The reader calls [tick] about once a second with the section under the
/// reading line and the sections whose last block is on screen; the
/// session returns sections that just became read.
class ReadingSession {
  ReadingSession({required this._words, required Set<String> alreadyRead})
    : _read = {...alreadyRead};

  final Map<String, int> _words;
  final Set<String> _read;
  final _seconds = <String, double>{};
  final _endSeen = <String>{};

  double secondsIn(String id) => _seconds[id] ?? 0;
  bool endSeen(String id) => _endSeen.contains(id);

  /// Keeps the session in sync with manual changes.
  void setRead(String id, bool read) => read ? _read.add(id) : _read.remove(id);

  List<String> tick({
    required String? current,
    required Iterable<String> visibleEnds,
    required double seconds,
  }) {
    if (current != null && _words.containsKey(current)) {
      _seconds[current] = secondsIn(current) + seconds;
    }
    for (final id in visibleEnds) {
      if (_words.containsKey(id)) _endSeen.add(id);
    }
    final newlyRead = <String>[];
    for (final id in _endSeen) {
      if (_read.contains(id)) continue;
      if (ReadingRule.isRead(
        words: _words[id]!,
        endSeen: true,
        secondsSpent: secondsIn(id),
      )) {
        _read.add(id);
        newlyRead.add(id);
      }
    }
    return newlyRead;
  }
}
