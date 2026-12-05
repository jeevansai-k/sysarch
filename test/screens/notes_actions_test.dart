import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/notes_repository.dart';
import 'package:sysarch/features/notes/notes_export.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

class _CaptureExporter implements NotesExporter {
  String? markdown;
  @override
  Future<String?> export(String markdown) async {
    this.markdown = markdown;
    return 'Notes saved as sysarch-notes.md';
  }
}

void main() {
  late AppDatabase db;
  late Directory media;
  late NotesRepository repo;

  setUp(() async {
    db = await importedDb();
    media = await Directory.systemTemp.createTemp('sysarch_notes_actions');
    repo = NotesRepository(db, mediaDir: media, clock: FixedClock(testNow()));
  });
  tearDown(() async {
    await db.close();
    if (await media.exists()) await media.delete(recursive: true);
  });

  testWidgets('swipe deletes a note and Undo brings it back', (tester) async {
    await tester.runAsync(
      () => repo.addNote(
        topicId: 'how-to-study-system-design',
        body: 'Spacing beats cramming',
      ),
    );
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(db: db, location: '/notes', noteMedia: media),
    );
    await settle(tester);
    expect(find.text('Spacing beats cramming'), findsOneWidget);
    await tester.drag(
      find.text('Spacing beats cramming'),
      const Offset(-600, 0),
    );
    await settle(tester);
    expect(find.text('Spacing beats cramming'), findsNothing);
    expect(find.text('Note deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Spacing beats cramming'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Export writes Markdown grouped by lesson', (tester) async {
    await tester.runAsync(
      () => repo.addNote(
        topicId: 'how-to-study-system-design',
        body: 'Retrieval practice works',
      ),
    );
    final exporter = _CaptureExporter();
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(
        db: db,
        location: '/notes',
        noteMedia: media,
        overrides: [notesExporterProvider.overrideWithValue(exporter)],
      ),
    );
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Export notes'));
    await settle(tester);
    expect(exporter.markdown, contains('# Sysarch notes'));
    expect(exporter.markdown, contains('## 0.1.1  How to study system design'));
    expect(exporter.markdown, contains('Retrieval practice works'));
    expect(find.text('Notes saved as sysarch-notes.md'), findsOneWidget);
    await unmount(tester);
  });
}
