@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/progress_repository.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  setUpAll(() async {
    db = await importedDb();
    // Pin lesson lengths so Today's finish estimate doesn't move every time
    // more course content is written.
    await db.customStatement('UPDATE topics SET est_minutes = 15');
    final p = ProgressRepository(db, clock: FixedClock(testNow()));
    for (final id in [
      'performance-vs-scalability.overview',
      'latency-vs-throughput.overview',
      'cache.overview',
    ]) {
      await p.markRead(id, manual: true);
    }
    await p.recordVisit('cache', 'cache.cache-aside');
    // A short streak and a month of study for Today and Insights.
    for (final (day, mins) in [
      ('2026-11-02', 25),
      ('2026-11-03', 40),
      ('2026-11-10', 15),
      ('2026-11-18', 30),
      ('2026-11-24', 20),
      ('2026-11-25', 45),
      ('2026-11-26', 35),
    ]) {
      await db.customStatement(
        'INSERT INTO daily_activity(day, sections_read, study_seconds) '
        'VALUES (?, 2, ?)',
        [day, mins * 60],
      );
    }
  });
  tearDownAll(() => db.close());

  Future<void> shot(
    WidgetTester tester,
    String name, {
    required String location,
    bool desktop = false,
    AppSettings settings = const AppSettings(),
    double textScale = 1,
    Size? size,
  }) async {
    setSurface(tester, desktop: desktop, textScale: textScale, size: size);
    await tester.pumpWidget(
      buildTestApp(db: db, location: location, settings: settings),
    );
    await settle(tester);
    await expectLater(
      find.byType(Directionality).first,
      matchesGoldenFile('../goldens/$name.png'),
    );
    await unmount(tester);
  }

  testWidgets(
    'today · phone · light',
    (t) => shot(t, 'today_phone_light', location: '/today'),
  );
  testWidgets(
    'learn · phone · light',
    (t) => shot(t, 'learn_phone_light', location: '/learn'),
  );
  testWidgets(
    'learn · phone · dark',
    (t) => shot(
      t,
      'learn_phone_dark',
      location: '/learn',
      settings: const AppSettings(appearance: AppearanceMode.dark),
    ),
  );
  testWidgets(
    'reader · phone · light',
    (t) => shot(
      t,
      'reader_phone_light',
      location: '/learn/topic/what-a-system-designer-does?section=what-a-system-designer-does.the-building-blocks-you-will-meet',
    ),
  );
  testWidgets(
    'reader · phone · dark',
    (t) => shot(
      t,
      'reader_phone_dark',
      location: '/learn/topic/how-to-study-system-design?section=how-to-study-system-design.the-four-tools-the-course-gives-you',
      settings: const AppSettings(appearance: AppearanceMode.dark),
    ),
  );
  testWidgets(
    'reader · phone · 200% text',
    (t) => shot(
      t,
      'reader_phone_xl',
      location: '/learn/topic/how-to-study-system-design',
      textScale: 2,
    ),
  );
  testWidgets(
    'module · phone · light',
    (t) => shot(
      t,
      'module_phone_light',
      location: '/learn/module/how-to-use-this-course',
    ),
  );
  testWidgets(
    'quiz · phone · light',
    (t) => shot(
      t,
      'quiz_phone_light',
      location: '/learn/module/how-to-use-this-course/quiz',
    ),
  );
  testWidgets(
    'onboarding · phone',
    (t) => shot(
      t,
      'onboarding_phone_light',
      location: '/onboarding',
      settings: const AppSettings(onboarded: false),
    ),
  );
  testWidgets(
    'insights · phone',
    (t) => shot(t, 'insights_phone_light', location: '/insights'),
  );
  testWidgets(
    'settings · phone',
    (t) => shot(t, 'settings_phone_light', location: '/settings'),
  );
  testWidgets(
    'learn split · desktop',
    (t) => shot(
      t,
      'learn_desktop_light',
      location: '/learn/topic/what-a-system-designer-does',
      desktop: true,
    ),
  );
  testWidgets(
    'today · tablet',
    (t) => shot(
      t,
      'today_tablet_dark',
      location: '/today',
      size: const Size(820, 1180),
      settings: const AppSettings(appearance: AppearanceMode.dark),
    ),
  );
}
