// Spike B on a real target: run with
//   flutter test integration_test/fts5_platform_test.dart -d <linux|windows|macos|android-device>
// drift_flutter opens SQLite the same way the app will.

import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sysarch/spikes/fts5_spike.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('FTS5 is available through drift_flutter', (tester) async {
    // A temp folder, never the user's Documents (drift_flutter's default).
    final dir = await Directory.systemTemp.createTemp('sysarch_fts5_');
    addTearDown(() => dir.delete(recursive: true));
    final executor = driftDatabase(
      name: 'fts5_spike',
      native: DriftNativeOptions(databaseDirectory: () async => dir),
    );
    final result = await runFts5Spike(executor);
    // ignore: avoid_print
    print('FTS5 spike OK — SQLite ${result.sqliteVersion}');
    expect(result.topTitleForCache, 'Cache');
    expect(result.prefixHits, greaterThanOrEqualTo(2));
    expect(result.stemmedHits, greaterThanOrEqualTo(1));
    expect(result.diacriticHits, 1);
  });
}
