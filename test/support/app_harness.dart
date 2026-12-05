import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/app.dart';
import 'package:sysarch/app/providers.dart';
import 'package:sysarch/app/reminders.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/content_import/content_importer.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';
import 'package:sysarch/router.dart';

/// Fixed "now" for deterministic screens: Friday 27 Nov 2026, 10:00.
DateTime testNow() => DateTime(2026, 11, 27, 10);

Widget buildTestApp({
  required AppDatabase db,
  String location = '/today',
  AppSettings settings = const AppSettings(),
  Clock? clock,
  Directory? noteMedia,
  ReminderScheduler? reminders,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      contentReadyProvider.overrideWith((ref) async => ImportOutcome.upToDate),
      initialSettingsProvider.overrideWithValue(settings),
      clockProvider.overrideWithValue(clock ?? FixedClock(testNow())),
      if (noteMedia != null) noteMediaDirProvider.overrideWithValue(noteMedia),
      if (reminders != null)
        reminderSchedulerProvider.overrideWithValue(reminders),
      ...overrides,
      routerProvider.overrideWith((ref) {
        final r = buildRouter(initialLocation: location);
        ref.onDispose(r.dispose);
        return r;
      }),
    ],
    child: const SysarchApp(),
  );
}

/// Phone (390×844 @3x, Android → touch type scale) or desktop (1280×800).
void setSurface(
  WidgetTester tester, {
  required bool desktop,
  Size? size,
  double textScale = 1,
}) {
  final view = tester.view;
  if (desktop) {
    view.physicalSize = size ?? const Size(1280, 800);
    view.devicePixelRatio = 1;
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  } else {
    view.physicalSize = (size ?? const Size(390, 844)) * 3;
    view.devicePixelRatio = 3;
    view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  }
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    debugDefaultTargetPlatformOverride = null;
  });
}

/// Pumps until async providers and images settle (real I/O via runAsync).
Future<void> settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(seconds: 1));
}

/// Unmounts the app so timers and streams are disposed before the test ends.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}
