import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../data/db/app_database.dart';

/// Opens the app database in the app-support folder — never the user's
/// Documents (drift_flutter's default; see docs/spikes/phase0-spikes.md).
AppDatabase openAppDatabase() {
  final QueryExecutor executor = driftDatabase(
    name: 'sysarch',
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
  );
  return AppDatabase(executor);
}

/// Folder for images saved into notes (inside app support, like the DB).
Future<Directory> noteMediaDirectory() async {
  final base = await getApplicationSupportDirectory();
  return Directory('${base.path}${Platform.pathSeparator}note_media');
}

/// Registers bundled font and content licenses for the licenses page.
void registerLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, file) in [
      ('Inter font', 'assets/fonts/Inter-OFL.txt'),
      ('JetBrains Mono font', 'assets/fonts/JetBrainsMono-OFL.txt'),
    ]) {
      final text = await rootBundle.loadString(file);
      yield LicenseEntryWithLineBreaks([pkg], text);
    }
    yield const LicenseEntryWithLineBreaks(
      ['The System Design Primer (content)'],
      'Copyright 2017 Donne Martin.\n\nCreative Commons Attribution 4.0 International License (CC BY 4.0)\n'
      'http://creativecommons.org/licenses/by/4.0/\n\n'
      'Sysarch adapts this work: it is converted into lessons, cards and exercises, images are re-encoded, '
      'and additional review questions are generated from the original text. Sysarch is not affiliated with '
      'or endorsed by the original author.',
    );
  });
}

/// Keeps errors visible in debug and contained in release.
void installErrorHandlers() {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    if (previous != null) {
      previous(details);
    } else {
      FlutterError.presentError(details);
    }
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (details) => const SizedBox.shrink();
  }
}
