import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/analytics_repository.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';

import '../support/test_db.dart';

class _RecordingSink implements AnalyticsSink {
  final sent = <(String, List<AnalyticsEvent>)>[];
  @override
  Future<void> send(String installId, List<AnalyticsEvent> events) async =>
      sent.add((installId, events));
}

void main() {
  late AppDatabase db;
  late AnalyticsRepository repo;
  late _RecordingSink sink;
  setUp(() {
    db = memoryDb();
    sink = _RecordingSink();
    repo = AnalyticsRepository(
      db,
      clock: FixedClock(DateTime(2026, 12, 5, 9)),
      sink: sink,
      random: Random(1),
    );
  });
  tearDown(() => db.close());

  test('nothing is queued without consent', () async {
    await repo.track('quiz_completed', {'score': 80}, consent: false);
    expect(await repo.pending(), isEmpty);
    expect(
      await SettingsRepository(db).getRaw(AnalyticsRepository.installIdKey),
      isNull,
    );
  });

  test('only allowed events and coarse props are queued', () async {
    await repo.track('quiz_completed', {
      'score': 80,
      'quiz': '1.1',
      'note': 'x' * 200,
    }, consent: true);
    await repo.track('note_text', {'text': 'secret'}, consent: true);
    final events = await repo.pending();
    expect(events, hasLength(1));
    expect(events.single.name, 'quiz_completed');
    expect(events.single.props, {'score': 80, 'quiz': '1.1'});
  });

  test('flush hands events to the sink and empties the queue', () async {
    await repo.track('exercise_completed', {'exercise': 'e'}, consent: true);
    await repo.track('quiz_completed', {'score': 50}, consent: true);
    final id = await repo.installId();
    expect(id, hasLength(32));
    await repo.flush();
    expect(sink.sent.single.$1, id);
    expect(sink.sent.single.$2.map((e) => e.name), [
      'exercise_completed',
      'quiz_completed',
    ]);
    expect(await repo.pending(), isEmpty);
    await repo.flush();
    expect(sink.sent, hasLength(1));
  });

  test('withdrawing consent clears the queue and the install ID', () async {
    await repo.track('quiz_completed', {'score': 50}, consent: true);
    final before = await repo.installId();
    await repo.withdraw();
    expect(await repo.pending(), isEmpty);
    expect(
      await SettingsRepository(db).getRaw(AnalyticsRepository.installIdKey),
      isNull,
    );
    final after = await AnalyticsRepository(db).installId();
    expect(after, isNot(before));
  });

  group('onboarded flag', () {
    test('fresh install is not onboarded', () {
      expect(AppSettings.fromMap(const {}).onboarded, isFalse);
    });
    test('settings saved before onboarding existed count as onboarded', () {
      expect(
        AppSettings.fromMap(const {'appearance': 'dark'}).onboarded,
        isTrue,
      );
    });
    test('an explicit value wins', () {
      expect(
        AppSettings.fromMap(const {'appearance': 'dark', 'onboarded': 'false'})
            .onboarded,
        isFalse,
      );
    });
  });
}
