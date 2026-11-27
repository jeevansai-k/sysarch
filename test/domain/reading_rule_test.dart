import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/domain/services/reading_rule.dart';
import 'package:sysarch/features/reader/reading_session.dart';

void main() {
  group('ReadingRule', () {
    test('required time is 30% of reading time, capped at 60 s', () {
      expect(
        ReadingRule.requiredSeconds(200),
        closeTo(18, 1e-9),
      ); // 1 min → 18 s
      expect(ReadingRule.requiredSeconds(2000), 60);
      expect(ReadingRule.requiredSeconds(0), 0);
    });

    test('needs the end on screen and enough time', () {
      expect(
        ReadingRule.isRead(words: 200, endSeen: false, secondsSpent: 999),
        isFalse,
      );
      expect(
        ReadingRule.isRead(words: 200, endSeen: true, secondsSpent: 17),
        isFalse,
      );
      expect(
        ReadingRule.isRead(words: 200, endSeen: true, secondsSpent: 18),
        isTrue,
      );
    });
  });

  group('studyDay (04:00 rollover)', () {
    test('03:59 belongs to the previous day', () {
      expect(studyDayKey(DateTime(2026, 11, 27, 3, 59)), '2026-11-26');
      expect(studyDayKey(DateTime(2026, 11, 27, 4, 0)), '2026-11-27');
    });
  });

  group('ReadingSession', () {
    test('marks a section once time and end conditions are met', () {
      final s = ReadingSession(words: {'a': 200, 'b': 400}, alreadyRead: {});
      for (var i = 0; i < 17; i++) {
        expect(
          s.tick(current: 'a', visibleEnds: const [], seconds: 1),
          isEmpty,
        );
      }
      expect(s.tick(current: 'a', visibleEnds: const ['a'], seconds: 1), ['a']);
      expect(
        s.tick(current: 'a', visibleEnds: const ['a'], seconds: 1),
        isEmpty,
      ); // once only
    });

    test('scrolling past without reading does not count', () {
      final s = ReadingSession(words: {'a': 400}, alreadyRead: {});
      expect(
        s.tick(current: null, visibleEnds: const ['a'], seconds: 1),
        isEmpty,
      );
      expect(s.secondsIn('a'), 0);
    });

    test('ignores unknown and already-read sections; manual changes sync', () {
      final s = ReadingSession(words: {'a': 10}, alreadyRead: {'a'});
      expect(
        s.tick(current: 'x', visibleEnds: const ['a', 'x'], seconds: 30),
        isEmpty,
      );
      s.setRead('a', false);
      expect(s.tick(current: 'a', visibleEnds: const ['a'], seconds: 30), [
        'a',
      ]);
    });
  });
}
