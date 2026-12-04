import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/notes_repository.dart';
import 'package:sysarch/domain/models/note.dart';
import 'package:sysarch/features/notes/note_widgets.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

/// Global center of [substring] inside rendered text.
Offset textCenter(WidgetTester tester, String substring) {
  final ctx = find.textRange.ofSubstring(substring).evaluate().first;
  final boxes = ctx.renderObject.getBoxesForSelection(
    TextSelection(
      baseOffset: ctx.textRange.start,
      extentOffset: ctx.textRange.end,
    ),
  );
  return ctx.renderObject.localToGlobal(boxes.first.toRect().center);
}

/// Whether some rendered text paints [substring] with a background color.
bool isHighlighted(WidgetTester tester, String substring) {
  for (final rt in tester.widgetList<RichText>(find.byType(RichText))) {
    var found = false;
    rt.text.visitChildren((span) {
      if (span is TextSpan &&
          (span.text ?? '').contains(substring) &&
          span.style?.backgroundColor != null) {
        found = true;
        return false;
      }
      return true;
    });
    if (found) return true;
  }
  return false;
}

void main() {
  late AppDatabase db;
  late Directory media;
  late NotesRepository repo;

  setUp(() async {
    db = await importedDb();
    media = await Directory.systemTemp.createTemp('sysarch_notes_ui');
    repo = NotesRepository(db, mediaDir: media, clock: FixedClock(testNow()));
  });
  tearDown(() async {
    await db.close();
    if (await media.exists()) await media.delete(recursive: true);
  });

  Future<List<Note>> allNotes(WidgetTester tester) async =>
      (await tester.runAsync(() => repo.watchAll().first))!;

  Future<void> start(
    WidgetTester tester,
    String location, {
    bool desktop = false,
  }) async {
    setSurface(tester, desktop: desktop);
    await tester.pumpWidget(
      buildTestApp(db: db, location: location, noteMedia: media),
    );
    await settle(tester);
  }

  testWidgets('select a word → Highlight saves it and paints it', (
    tester,
  ) async {
    await start(tester, '/learn/topic/how-to-study-system-design');
    await tester.longPressAt(textCenter(tester, 'memorise'));
    await settle(tester);

    expect(find.text('Highlight'), findsOneWidget);
    expect(find.text('Add Note'), findsOneWidget);
    await tester.tap(find.text('Highlight'));
    await settle(tester);

    final notes = await allNotes(tester);
    expect(notes, hasLength(1));
    final n = notes.single;
    expect(n.kind, NoteKind.highlight);
    expect(n.topicId, 'how-to-study-system-design');
    expect(n.sectionId, 'how-to-study-system-design.overview');
    expect(n.quote, 'memorise');
    expect(n.anchors.single.blockId, 'how-to-study-system-design.overview/0');
    expect(isHighlighted(tester, 'memorise'), isTrue);
    await unmount(tester);
  });

  testWidgets('tap a highlight → write a note → it is saved', (tester) async {
    await repo.addHighlight(
      topicId: 'how-to-study-system-design',
      sectionId: 'how-to-study-system-design.overview',
      anchors: const [
        TextAnchor(
          blockId: 'how-to-study-system-design.overview/0',
          start: 23,
          end: 36,
          text: 'list of facts',
        ),
      ],
    );
    await start(tester, '/learn/topic/how-to-study-system-design');
    expect(isHighlighted(tester, 'list of facts'), isTrue);

    await tester.tapAt(textCenter(tester, 'list of facts'));
    await settle(tester);
    expect(find.text('Color'), findsOneWidget);
    await tester.enterText(find.byType(CupertinoTextField), 'Practise recall');
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    // Change the color, then close with Escape.
    await tester.tap(find.bySemanticsLabel('Blue highlight'));
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    final n = (await allNotes(tester)).single;
    expect(n.body, 'Practise recall');
    expect(n.color, HighlightColor.blue);
    await unmount(tester);
  });

  testWidgets('a diagram can be saved to Notes from its zoom view', (
    tester,
  ) async {
    await start(tester, '/learn/topic/what-a-system-designer-does');
    final diagram = find.bySemanticsLabel(RegExp('^Diagram: '));
    await tester.scrollUntilVisible(
      diagram,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.runAsync(
      () => Scrollable.ensureVisible(
        tester.element(diagram.first),
        alignment: 0.3,
      ),
    );
    await settle(tester);
    await tester.tap(diagram.first);
    await settle(tester);
    await tester.tap(find.text('Add to Notes'));
    await settle(tester, rounds: 12);
    expect(find.text('Saved to Notes'), findsWidgets);

    final n = (await allNotes(tester)).single;
    expect(n.kind, NoteKind.figure);
    expect(n.topicId, 'what-a-system-designer-does');
    expect(n.imagePath, endsWith('.png'));
    expect(
      await tester.runAsync(() => repo.imageFile(n.imagePath!).length()),
      greaterThan(1000),
    );
    await unmount(tester);
  });

  testWidgets('Notes tab groups by lesson, filters, and hides in recall mode', (
    tester,
  ) async {
    await repo.addHighlight(
      topicId: 'how-to-study-system-design',
      sectionId: 'how-to-study-system-design.overview',
      anchors: const [
        TextAnchor(
          blockId: 'how-to-study-system-design.overview/0',
          start: 0,
          end: 6,
          text: 'System',
        ),
      ],
      body: 'Caches cut latency',
    );
    await repo.addNote(
      topicId: 'what-a-system-designer-does',
      body: 'Push vs pull CDNs',
    );
    await repo.addNote(body: 'Loose thought');
    await start(tester, '/notes');

    expect(find.text('Notes'), findsWidgets);
    expect(find.text('Caches cut latency'), findsOneWidget);
    expect(find.text('Push vs pull CDNs'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);

    // Filter to highlights only.
    await tester.tap(find.text('Highlights').first);
    await settle(tester);
    expect(find.text('Caches cut latency'), findsOneWidget);
    expect(find.text('Push vs pull CDNs'), findsNothing);
    await tester.tap(find.text('All').first);
    await settle(tester);

    // Search.
    await tester.enterText(find.byType(CupertinoSearchTextField), 'pull');
    await settle(tester);
    expect(find.text('Push vs pull CDNs'), findsOneWidget);
    expect(find.text('Caches cut latency'), findsNothing);
    await tester.enterText(find.byType(CupertinoSearchTextField), '');
    await settle(tester);

    // Recall mode hides content until tapped.
    await tester.tap(find.bySemanticsLabel('Recall mode'));
    await settle(tester);
    expect(find.text('Recall, then tap to reveal'), findsNWidgets(3));
    final card = find.ancestor(
      of: find.text('Push vs pull CDNs'),
      matching: find.byType(NoteCard),
    );
    await tester.tap(card);
    await settle(tester);
    expect(find.text('Recall, then tap to reveal'), findsNWidgets(2));
    await unmount(tester);
  });

  testWidgets('Show in lesson opens the reader at the note', (tester) async {
    await repo.addNote(
      topicId: 'how-to-study-system-design',
      sectionId: 'how-to-study-system-design.overview',
      body: 'Remember eviction',
    );
    await start(tester, '/notes');
    await tester.tap(find.text('Remember eviction'));
    await settle(tester);
    await tester.tap(find.text('Show in lesson'));
    await settle(tester);
    expect(find.textContaining('How to study system design'), findsWidgets);
    expect(find.text('Mark as read'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('Add figure attaches a lesson figure to a note', (tester) async {
    await repo.addNote(
      topicId: 'what-a-system-designer-does',
      body: 'Dispatcher picks',
    );
    await start(tester, '/notes');
    await tester.tap(find.text('Dispatcher picks'));
    await settle(tester);
    await tester.tap(find.text('Add figure'));
    await settle(tester);
    expect(find.text('Add a figure'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('^Diagram: ')).last);
    await settle(tester, rounds: 10);
    final n = (await allNotes(tester)).single;
    expect(n.hasImage, isTrue);
    expect(n.kind, NoteKind.note);
    expect(find.text('Change figure'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('deleting asks for a second tap', (tester) async {
    await repo.addNote(
      topicId: 'how-to-study-system-design',
      body: 'Delete me',
    );
    await start(tester, '/notes');
    await tester.tap(find.text('Delete me'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Delete note'));
    await settle(tester);
    expect(await allNotes(tester), hasLength(1));
    await tester.tap(find.bySemanticsLabel('Confirm delete note'));
    await settle(tester);
    expect(await allNotes(tester), isEmpty);
    expect(find.text('No notes yet'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Notes tab meets tap-target, label and contrast guidelines', (
    tester,
  ) async {
    await repo.addNote(
      topicId: 'how-to-study-system-design',
      body: 'Accessible note',
    );
    final handle = tester.ensureSemantics();
    await start(tester, '/notes');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
    await unmount(tester);
  });
}
