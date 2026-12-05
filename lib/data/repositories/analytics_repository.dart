import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../db/app_database.dart';
import 'settings_repository.dart';

/// One queued usage event.
class AnalyticsEvent {
  const AnalyticsEvent({
    required this.name,
    required this.props,
    required this.at,
  });
  final String name;
  final Map<String, Object> props;
  final DateTime at;
}

/// Where queued events go. v1 has no provider (D7), so nothing ever leaves
/// the device: the only sink is [NoopAnalyticsSink].
abstract class AnalyticsSink {
  Future<void> send(String installId, List<AnalyticsEvent> events);
}

class NoopAnalyticsSink implements AnalyticsSink {
  const NoopAnalyticsSink();
  @override
  Future<void> send(String installId, List<AnalyticsEvent> events) async {}
}

/// Consent-gated local event queue (plan.md §14). Events are coarse:
/// a name from [allowed] and a few numbers or short IDs. Never note text,
/// card text or history. Crash reporting is not collected in v1.
class AnalyticsRepository {
  AnalyticsRepository(
    this.db, {
    this.clock = const SystemClock(),
    this.sink = const NoopAnalyticsSink(),
    Random? random,
  }) : _random = random ?? Random.secure();

  final AppDatabase db;
  final Clock clock;
  final AnalyticsSink sink;
  final Random _random;

  static const installIdKey = 'analyticsInstallId';
  static const allowed = {
    'onboarding_completed',
    'review_session_completed',
    'quiz_completed',
    'exercise_completed',
  };

  /// Queues [name] only when [consent] is given and the event is allowed.
  /// Prop values must be numbers, booleans or strings of at most 64 chars.
  Future<void> track(
    String name,
    Map<String, Object> props, {
    required bool consent,
  }) async {
    if (!consent || !allowed.contains(name)) return;
    final clean = <String, Object>{
      for (final e in props.entries)
        if (e.value is num || e.value is bool)
          e.key: e.value
        else if (e.value is String && (e.value as String).length <= 64)
          e.key: e.value,
    };
    await installId();
    await db
        .into(db.analyticsQueue)
        .insert(
          AnalyticsQueueCompanion.insert(
            name: name,
            propsJson: jsonEncode(clean),
            createdAt: clock.now(),
          ),
        );
  }

  /// Pseudonymous random ID, created on first use after consent.
  Future<String> installId() async {
    final settings = SettingsRepository(db);
    final existing = await settings.getRaw(installIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final id = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await settings.setRaw(installIdKey, id);
    return id;
  }

  Future<List<AnalyticsEvent>> pending() async {
    final rows = await (db.select(
      db.analyticsQueue,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return [
      for (final r in rows)
        AnalyticsEvent(
          name: r.name,
          props: (jsonDecode(r.propsJson) as Map).cast<String, Object>(),
          at: r.createdAt,
        ),
    ];
  }

  /// Hands queued events to the sink, then removes them.
  Future<void> flush() async {
    final rows =
        await (db.select(db.analyticsQueue)
              ..orderBy([(t) => OrderingTerm.asc(t.id)])
              ..limit(200))
            .get();
    if (rows.isEmpty) return;
    final id = await installId();
    await sink.send(id, [
      for (final r in rows)
        AnalyticsEvent(
          name: r.name,
          props: (jsonDecode(r.propsJson) as Map).cast<String, Object>(),
          at: r.createdAt,
        ),
    ]);
    await (db.delete(
      db.analyticsQueue,
    )..where((t) => t.id.isSmallerOrEqualValue(rows.last.id))).go();
  }

  /// Withdrawing consent clears the queue and forgets the install ID.
  Future<void> withdraw() async {
    await db.delete(db.analyticsQueue).go();
    await (db.delete(
      db.settings,
    )..where((t) => t.key.equals(installIdKey))).go();
  }
}
