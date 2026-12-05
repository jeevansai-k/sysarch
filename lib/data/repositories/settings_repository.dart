import 'package:drift/drift.dart' show InsertMode;
import 'package:flutter/foundation.dart';

import '../db/app_database.dart';

enum AppearanceMode { system, light, dark }

/// Which slice of the course Today recommends (docs/CURRICULUM.md §5).
enum StudyPath {
  complete('Complete course', 'All 337 lessons in order'),
  interview(
    'Interview sprint',
    'The interview-track lessons and design exercises',
  ),
  data('Data systems deep dive', 'Parts 1–3 and 5'),
  engineering('Engineering practices', 'Parts 1 and 7');

  const StudyPath(this.label, this.description);
  final String label;
  final String description;

  /// Whether a lesson with this [code] ("3.1.4") and interview flag belongs.
  bool includes({required String code, required bool core}) {
    final part = code.split('.').first;
    return switch (this) {
      complete => true,
      interview => core || part == '0',
      data => const {'0', '1', '2', '3', '5'}.contains(part),
      engineering => const {'0', '1', '7'}.contains(part),
    };
  }
}

/// User preferences (plan.md §11 Settings).
@immutable
class AppSettings {
  const AppSettings({
    this.appearance = AppearanceMode.system,
    this.readingScale = 1.0,
    this.reduceMotion = false,
    this.reduceTransparency = false,
    this.dailyGoalMinutes = 40,
    this.studyPath = StudyPath.complete,
    this.newCardsPerDay = 15,
    this.remindersOn = false,
    this.reminderMinutes = 19 * 60,
    this.onboarded = true,
    this.analyticsOn = false,
    this.reminderAsked = false,
  });

  final AppearanceMode appearance;

  /// Lesson text size multiplier (0.85–1.4), on top of the system scale.
  final double readingScale;

  /// Always reduce motion, even if the OS setting is off.
  final bool reduceMotion;

  /// Solid instead of translucent materials.
  final bool reduceTransparency;

  /// Study time per day the learner aims for (pacing, finish date).
  final int dailyGoalMinutes;
  final StudyPath studyPath;

  /// New recall cards introduced per day.
  final int newCardsPerDay;

  /// Daily study reminder, at [reminderMinutes] after midnight.
  final bool remindersOn;
  final int reminderMinutes;

  /// First-launch onboarding finished. A fresh install loads `false` from
  /// an empty settings table; the constructor default keeps tests direct.
  final bool onboarded;

  /// Consent to queue coarse usage events (plan.md §14). Off by default.
  final bool analyticsOn;

  /// The learner has been asked once whether they want reminders.
  final bool reminderAsked;

  static const minReadingScale = 0.85;
  static const maxReadingScale = 1.4;
  static const goalChoices = [20, 40, 60];

  AppSettings copyWith({
    AppearanceMode? appearance,
    double? readingScale,
    bool? reduceMotion,
    bool? reduceTransparency,
    int? dailyGoalMinutes,
    StudyPath? studyPath,
    int? newCardsPerDay,
    bool? remindersOn,
    int? reminderMinutes,
    bool? onboarded,
    bool? analyticsOn,
    bool? reminderAsked,
  }) => AppSettings(
    appearance: appearance ?? this.appearance,
    readingScale: readingScale ?? this.readingScale,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    reduceTransparency: reduceTransparency ?? this.reduceTransparency,
    dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    studyPath: studyPath ?? this.studyPath,
    newCardsPerDay: newCardsPerDay ?? this.newCardsPerDay,
    remindersOn: remindersOn ?? this.remindersOn,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    onboarded: onboarded ?? this.onboarded,
    analyticsOn: analyticsOn ?? this.analyticsOn,
    reminderAsked: reminderAsked ?? this.reminderAsked,
  );

  Map<String, String> toMap() => {
    'appearance': appearance.name,
    'readingScale': readingScale.toStringAsFixed(2),
    'reduceMotion': '$reduceMotion',
    'reduceTransparency': '$reduceTransparency',
    'dailyGoalMinutes': '$dailyGoalMinutes',
    'studyPath': studyPath.name,
    'newCardsPerDay': '$newCardsPerDay',
    'remindersOn': '$remindersOn',
    'reminderMinutes': '$reminderMinutes',
    'onboarded': '$onboarded',
    'analyticsOn': '$analyticsOn',
    'reminderAsked': '$reminderAsked',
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
      dailyGoalMinutes: (int.tryParse(m['dailyGoalMinutes'] ?? '') ?? 40).clamp(
        5,
        240,
      ),
      studyPath:
          StudyPath.values.where((e) => e.name == m['studyPath']).firstOrNull ??
          StudyPath.complete,
      newCardsPerDay: (int.tryParse(m['newCardsPerDay'] ?? '') ?? 15).clamp(
        0,
        100,
      ),
      remindersOn: m['remindersOn'] == 'true',
      reminderMinutes: (int.tryParse(m['reminderMinutes'] ?? '') ?? 19 * 60)
          .clamp(0, 24 * 60 - 1),
      // Settings saved before onboarding existed mean an existing user.
      onboarded:
          m['onboarded'] == 'true' ||
          (m.isNotEmpty && !m.containsKey('onboarded')),
      analyticsOn: m['analyticsOn'] == 'true',
      reminderAsked: m['reminderAsked'] == 'true',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.appearance == appearance &&
      other.readingScale == readingScale &&
      other.reduceMotion == reduceMotion &&
      other.reduceTransparency == reduceTransparency &&
      other.dailyGoalMinutes == dailyGoalMinutes &&
      other.studyPath == studyPath &&
      other.newCardsPerDay == newCardsPerDay &&
      other.remindersOn == remindersOn &&
      other.reminderMinutes == reminderMinutes &&
      other.onboarded == onboarded &&
      other.analyticsOn == analyticsOn &&
      other.reminderAsked == reminderAsked;

  @override
  int get hashCode => Object.hash(
    appearance,
    readingScale,
    reduceMotion,
    reduceTransparency,
    dailyGoalMinutes,
    studyPath,
    newCardsPerDay,
    remindersOn,
    reminderMinutes,
    onboarded,
    analyticsOn,
    reminderAsked,
  );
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
