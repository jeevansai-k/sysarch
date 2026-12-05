import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/repositories/progress_repository.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';

import '../support/test_db.dart';

void main() {
  test('settings round-trip and clamp bad values', () async {
    final db = memoryDb();
    final repo = SettingsRepository(db);
    // A fresh install has not been onboarded yet.
    expect(await repo.load(), const AppSettings(onboarded: false));
    const s = AppSettings(
      appearance: AppearanceMode.dark,
      readingScale: 1.2,
      reduceMotion: true,
    );
    await repo.save(s);
    expect(await repo.load(), s);
    await repo.setRaw('readingScale', '9');
    await repo.setRaw('appearance', 'purple');
    final loaded = await repo.load();
    expect(loaded.readingScale, AppSettings.maxReadingScale);
    expect(loaded.appearance, AppearanceMode.system);
    await db.close();
  });

  test('markRead is idempotent and counts daily activity once', () async {
    final db = memoryDb();
    final clock = FixedClock(DateTime(2026, 11, 27, 2)); // before 04:00 → 26th
    final repo = ProgressRepository(db, clock: clock);
    expect(await repo.markRead('cache.overview', manual: false), isTrue);
    expect(await repo.markRead('cache.overview', manual: true), isFalse);
    final rows = await db.select(db.dailyActivity).get();
    expect(rows.single.day, '2026-11-26');
    expect(rows.single.sectionsRead, 1);
    await repo.markUnread('cache.overview');
    expect(await repo.readSections(), isEmpty);
    await repo.addStudySeconds(30);
    expect((await db.select(db.dailyActivity).getSingle()).studySeconds, 30);
    await db.close();
  });

  test('last visit tracks the most recent topic', () async {
    final db = memoryDb();
    final clock = FixedClock(DateTime(2026, 11, 27, 10));
    final repo = ProgressRepository(db, clock: clock);
    await repo.recordVisit('cache', 'cache.overview');
    clock.advance(const Duration(minutes: 1));
    await repo.recordVisit('dns', null);
    expect((await repo.lastVisit())!.topicId, 'dns');
    clock.advance(const Duration(minutes: 1));
    await repo.recordVisit('cache', 'cache.write-through');
    final v = (await repo.lastVisit())!;
    expect(v.topicId, 'cache');
    expect(v.sectionId, 'cache.write-through');
    await db.close();
  });
}
