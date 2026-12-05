import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'app/providers.dart';
import 'app/reminders.dart';
import 'app/startup.dart';
import 'data/repositories/notes_repository.dart';
import 'data/repositories/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers();
  registerLicenses();
  final db = openAppDatabase();
  final noteMedia = await noteMediaDirectory();
  var settings = const AppSettings();
  try {
    settings = await SettingsRepository(db).load();
  } catch (e) {
    debugPrint('Settings could not be loaded, using defaults: $e');
  }
  // Images of notes deleted last session (kept for Undo) are removed now.
  unawaited(
    NotesRepository(db, mediaDir: noteMedia).cleanOrphanMedia().catchError((
      Object e,
    ) {
      debugPrint('Note media cleanup failed: $e');
      return 0;
    }),
  );
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        noteMediaDirProvider.overrideWithValue(noteMedia),
        reminderSchedulerProvider.overrideWithValue(LocalReminderScheduler()),
      ],
      child: const SysarchApp(),
    ),
  );
}
