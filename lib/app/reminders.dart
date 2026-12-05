import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/services/reading_rule.dart';
import '../domain/services/reminder_planner.dart';
import '../domain/services/streaks.dart';
import '../router.dart';
import 'providers.dart';

/// Shows the study reminder. Exactly one reminder is ever pending.
abstract class ReminderScheduler {
  /// Asks the OS for permission to notify; true when allowed.
  Future<bool> requestPermission();

  /// Whether notifications are allowed, where the OS can say without
  /// prompting (Android); null elsewhere.
  Future<bool?> permissionStatus();
  Future<void> schedule(PlannedReminder reminder);
  Future<void> cancel();

  /// Called with a route when the learner taps a reminder.
  set onOpen(void Function(String route)? handler);
}

/// Does nothing; used in tests and where notifications are unsupported.
/// Records the last call so tests can inspect it.
class NoopReminderScheduler implements ReminderScheduler {
  PlannedReminder? scheduled;
  bool permission = true;
  bool? status;
  int cancels = 0;

  @override
  Future<bool?> permissionStatus() async => status;

  @override
  set onOpen(void Function(String route)? handler) {}

  @override
  Future<bool> requestPermission() async => permission;

  @override
  Future<void> schedule(PlannedReminder reminder) async => scheduled = reminder;

  @override
  Future<void> cancel() async {
    scheduled = null;
    cancels++;
  }
}

/// flutter_local_notifications. Android, iOS and macOS schedule with the
/// OS (inexact on Android, so no exact-alarm permission is needed). Linux
/// and Windows have no OS scheduling for unpackaged apps, so the reminder
/// is shown by an in-app timer while Sysarch is running (plan.md §13).
class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler();

  static const _id = 1;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  Timer? _timer;
  void Function(String route)? _onOpen;
  String? _launchRoute;

  bool get _osScheduling =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  set onOpen(void Function(String route)? handler) {
    _onOpen = handler;
    final pending = _launchRoute;
    if (handler != null && pending != null) {
      _launchRoute = null;
      handler(pending);
    }
  }

  Future<void> _init() => _ready ??=
      () async {
        const darwin = DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: darwin,
            macOS: darwin,
            linux: LinuxInitializationSettings(
              defaultActionName: 'Open Sysarch',
            ),
            windows: WindowsInitializationSettings(
              appName: 'Sysarch',
              appUserModelId: 'Dev.Sysarch.App',
              guid: '4ff88e80-acab-4921-8543-0612dc533a7c',
            ),
          ),
          onDidReceiveNotificationResponse: (r) => _open(r.payload),
        );
        try {
          final launch = await _plugin.getNotificationAppLaunchDetails();
          if (launch?.didNotificationLaunchApp ?? false) {
            _open(launch!.notificationResponse?.payload);
          }
        } on UnimplementedError {
          // Linux and Windows: the app is never launched by a reminder.
        }
      }().catchError((Object e) {
        _ready = null; // Try again next time rather than failing forever.
        throw e;
      });

  void _open(String? route) {
    if (route == null || !route.startsWith('/')) return;
    final handler = _onOpen;
    if (handler == null) {
      _launchRoute = route;
    } else {
      handler(route);
    }
  }

  /// Re-reads the zone each time: the learner may have travelled.
  Future<void> _syncTimeZone() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Time zone not found, using UTC: $e');
      tz.setLocalLocation(tz.UTC);
    }
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'study_reminders',
      'Study reminders',
      channelDescription: 'A daily reminder to review cards and study',
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    linux: LinuxNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  @override
  Future<bool> requestPermission() async {
    await _init();
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.requestNotificationsPermission() ?? false;
      case TargetPlatform.iOS:
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await ios?.requestPermissions(alert: true, sound: true) ?? false;
      case TargetPlatform.macOS:
        final mac = _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >();
        return await mac?.requestPermissions(alert: true, sound: true) ?? false;
      default:
        return true;
    }
  }

  @override
  Future<bool?> permissionStatus() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    await _init();
    return _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.areNotificationsEnabled();
  }

  @override
  Future<void> schedule(PlannedReminder r) async {
    await cancel();
    if (_osScheduling) {
      await _syncTimeZone();
      await _plugin.zonedSchedule(
        id: _id,
        title: r.title,
        body: r.body,
        payload: r.route,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } else {
      final wait = r.at.difference(DateTime.now());
      _timer = Timer(wait.isNegative ? Duration.zero : wait, () {
        unawaited(
          _plugin.show(
            id: _id,
            title: r.title,
            body: r.body,
            payload: r.route,
            notificationDetails: _details,
          ),
        );
      });
    }
  }

  @override
  Future<void> cancel() async {
    _timer?.cancel();
    _timer = null;
    await _init();
    if (_osScheduling) await _plugin.cancel(id: _id);
  }
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => NoopReminderScheduler(),
);

/// Keeps the one pending reminder in step with settings, due cards and
/// today's activity. Re-plans on start, on resume (the time zone may have
/// changed), after reviews and when settings change.
class ReminderSync {
  ReminderSync(this._ref);
  final Ref _ref;
  bool _running = false;
  bool _again = false;
  bool _force = false;
  bool _disposed = false;
  PlannedReminder? _last;
  bool? _wasOn;

  void request({bool force = false}) {
    _force |= force;
    if (_running) {
      _again = true;
      return;
    }
    unawaited(_loop());
  }

  Future<void> _loop() async {
    _running = true;
    try {
      do {
        _again = false;
        await _sync();
      } while (_again && !_disposed);
    } catch (e) {
      debugPrint('Reminder sync failed: $e');
    } finally {
      _running = false;
    }
  }

  Future<void> _sync() async {
    if (_disposed) return;
    final settings = _ref.read(settingsProvider);
    final scheduler = _ref.read(reminderSchedulerProvider);
    final force = _force;
    _force = false;
    if (!settings.remindersOn) {
      // Cancel once when switched off (and once at start, for leftovers).
      if (_wasOn ?? true) await scheduler.cancel();
      _wasOn = false;
      _last = null;
      return;
    }
    _wasOn = true;
    final now = _ref.read(clockProvider).now();
    final db = _ref.read(databaseProvider);
    final today = await (db.select(
      db.dailyActivity,
    )..where((d) => d.day.equals(studyDayKey(now)))).getSingleOrNull();
    final due = await _ref.read(reviewRepositoryProvider).dueTimes();
    if (_disposed) return;
    final plan = ReminderPlanner.plan(
      now: now,
      reminderMinutes: settings.reminderMinutes,
      dueTimes: due,
      studiedToday:
          today != null &&
          StreakCalculator.isActive(
            reviews: today.reviews,
            sectionsRead: today.sectionsRead,
            quizAnswers: today.quizAnswers,
            exercisesCompleted: today.exercisesCompleted,
          ),
    );
    if (!force && plan == _last) return;
    await scheduler.schedule(plan);
    _last = plan;
  }

  void dispose() => _disposed = true;
}

final reminderSyncProvider = Provider<ReminderSync>((ref) {
  final sync = ReminderSync(ref);
  final scheduler = ref.read(reminderSchedulerProvider);
  final router = ref.read(routerProvider);
  scheduler.onOpen = router.go;
  ref.listen(
    settingsProvider.select((s) => (s.remindersOn, s.reminderMinutes)),
    (_, _) => sync.request(),
  );
  ref.listen(reviewSummaryProvider, (_, _) => sync.request());
  ref.listen(activityProvider, (_, _) => sync.request());
  final lifecycle = AppLifecycleListener(
    onResume: () => sync.request(force: true),
  );
  ref.onDispose(() {
    lifecycle.dispose();
    sync.dispose();
    scheduler.onOpen = null;
  });
  sync.request(force: true);
  return sync;
});

/// Notification permission for the Settings status row (Android only).
final notificationPermissionProvider = FutureProvider.autoDispose<bool?>(
  (ref) => ref.watch(reminderSchedulerProvider).permissionStatus(),
);
