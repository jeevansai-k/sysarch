import 'package:drift/drift.dart' show InsertMode;
import 'package:flutter/foundation.dart';

import '../db/app_database.dart';

enum AppearanceMode { system, light, dark }

/// User preferences (plan.md §11 Settings).
@immutable
class AppSettings {
  const AppSettings({
    this.appearance = AppearanceMode.system,
    this.readingScale = 1.0,
    this.reduceMotion = false,
    this.reduceTransparency = false,
  });

  final AppearanceMode appearance;

  /// Lesson text size multiplier (0.85–1.4), on top of the system scale.
  final double readingScale;

  /// Always reduce motion, even if the OS setting is off.
  final bool reduceMotion;

  /// Solid instead of translucent materials.
  final bool reduceTransparency;

  static const minReadingScale = 0.85;
  static const maxReadingScale = 1.4;

  AppSettings copyWith({
    AppearanceMode? appearance,
    double? readingScale,
    bool? reduceMotion,
    bool? reduceTransparency,
  }) => AppSettings(
    appearance: appearance ?? this.appearance,
    readingScale: readingScale ?? this.readingScale,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    reduceTransparency: reduceTransparency ?? this.reduceTransparency,
  );

  Map<String, String> toMap() => {
    'appearance': appearance.name,
    'readingScale': readingScale.toStringAsFixed(2),
    'reduceMotion': '$reduceMotion',
    'reduceTransparency': '$reduceTransparency',
  };

  factory AppSettings.fromMap(Map<String, String> m) {
    final scale = double.tryParse(m['readingScale'] ?? '') ?? 1.0;
    return AppSettings(
      appearance:
          AppearanceMode.values
              .where((e) => e.name == m['appearance'])
              .firstOrNull ??
          AppearanceMode.system,
      readingScale: scale.clamp(minReadingScale, maxReadingScale),
      reduceMotion: m['reduceMotion'] == 'true',
      reduceTransparency: m['reduceTransparency'] == 'true',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.appearance == appearance &&
      other.readingScale == readingScale &&
      other.reduceMotion == reduceMotion &&
      other.reduceTransparency == reduceTransparency;

  @override
  int get hashCode =>
      Object.hash(appearance, readingScale, reduceMotion, reduceTransparency);
}

class SettingsRepository {
  SettingsRepository(this.db);
  final AppDatabase db;

  Future<AppSettings> load() async {
    final rows = await db.select(db.settings).get();
    return AppSettings.fromMap({for (final r in rows) r.key: r.value});
  }

  Future<void> save(AppSettings s) async {
    await db.batch((b) {
      for (final e in s.toMap().entries) {
        b.insert(
          db.settings,
          SettingsCompanion.insert(key: e.key, value: e.value),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  Future<String?> getRaw(String key) async => (await (db.select(
    db.settings,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setRaw(String key, String value) => db
      .into(db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
