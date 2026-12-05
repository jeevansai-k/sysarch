import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/bookmarks_repository.dart';
import 'package:sysarch/data/repositories/search_repository.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

const lesson1 = 'how-to-study-system-design';

void main() {
  late AppDatabase db;
  setUp(() async => db = await importedDb());
  tearDown(() => db.close());

  Future<void> start(
    WidgetTester tester,
    String location, {
    bool desktop = false,
  }) async {
    setSurface(tester, desktop: desktop);
    await tester.pumpWidget(buildTestApp(db: db, location: location));
    await settle(tester);
  }

  testWidgets('search finds a lesson and opens it', (tester) async {
    await start(tester, '/search');
    expect(find.text('Search the course'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'retrieval spacing');
    await settle(tester);
    expect(find.text('LESSON'), findsWidgets);
    expect(find.textContaining('How to study system design'), findsWidgets);
    await tester.tap(find.textContaining('How to study system design').first);
    await settle(tester);
    expect(
      find.textContaining(RegExp(r'0 of \d+ sections read')),
      findsOneWidget,
    );
    final recent = await tester.runAsync(() => SearchRepository(db).recent());
    expect(recent, ['retrieval spacing']);
    await unmount(tester);
  });

  testWidgets('no results shows a friendly message', (tester) async {
    await start(tester, '/search');
    await tester.enterText(find.byType(EditableText), 'zzqxqzz');
    await settle(tester);
    expect(find.text('No results'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Ctrl+K opens search on desktop', (tester) async {
    await start(tester, '/today', desktop: true);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(find.text('Search the course'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('saving a lesson lists it under Saved lessons', (tester) async {
    await start(tester, '/learn/topic/$lesson1');
    await tester.tap(find.bySemanticsLabel('Save lesson'));
    await settle(tester);
    final saved = await tester.runAsync(
      () =>
          BookmarksRepository(db).isSaved(BookmarksRepository.lesson, lesson1),
    );
    expect(saved, isTrue);
    expect(find.bySemanticsLabel('Remove from saved'), findsOneWidget);
    await unmount(tester);

    await start(tester, '/saved');
    expect(find.textContaining('How to study system design'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Saved lessons shows an empty state', (tester) async {
    await start(tester, '/saved');
    expect(find.text('No saved lessons'), findsOneWidget);
    await unmount(tester);
  });
}
