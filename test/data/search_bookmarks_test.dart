import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/bookmarks_repository.dart';
import 'package:sysarch/data/repositories/search_repository.dart';

import '../support/test_db.dart';

void main() {
  group('SearchRepository.buildQuery', () {
    test('quotes words and makes the last one a prefix', () {
      expect(
        SearchRepository.buildQuery('consistent hash'),
        '"consistent" "hash"*',
      );
    });

    test('strips FTS operators and punctuation', () {
      expect(
        SearchRepository.buildQuery('NEAR(a OR b) "x" -y*'),
        '"near" "a" "or" "b" "x" "y"*',
      );
    });

    test('returns null when there are no words', () {
      expect(SearchRepository.buildQuery('  ?! '), isNull);
      expect(SearchRepository.buildQuery(''), isNull);
    });

    test('caps the number of terms', () {
      final q = SearchRepository.buildQuery(
        List.generate(20, (i) => 'w$i').join(' '),
      )!;
      expect(RegExp('"').allMatches(q).length, 16);
    });
  });

  group('SearchHit.snippetRuns', () {
    test('splits marked matches', () {
      const hit = SearchHit(
        type: 'section',
        refId: 'r',
        topicId: 't',
        title: 'T',
        snippet: 'a \u0002hash\u0003 ring',
      );
      expect(hit.snippetRuns, [
        ('a ', false),
        ('hash', true),
        (' ring', false),
      ]);
    });
  });

  group('with bundled content', () {
    late AppDatabase db;
    late SearchRepository search;
    setUpAll(() async {
      db = await importedDb();
      search = SearchRepository(db, clock: FixedClock(DateTime(2027, 3, 1)));
    });
    tearDownAll(() => db.close());

    test('finds lessons by title words, best match first', () async {
      final hits = await search.search('consistent hashing');
      expect(hits, isNotEmpty);
      expect(
        hits.take(5).any((h) => h.title.toLowerCase().contains('hash')),
        isTrue,
      );
    });

    test('prefix matching supports search-as-you-type', () async {
      final hits = await search.search('idempot');
      expect(hits, isNotEmpty);
    });

    test('scopes restrict content types', () async {
      final cards = await search.search(
        'replication',
        scope: SearchScope.cards,
      );
      expect(cards, isNotEmpty);
      expect(
        cards.every((h) => h.type == 'card' || h.type == 'glossary'),
        isTrue,
      );
      final lessons = await search.search(
        'replication',
        scope: SearchScope.lessons,
      );
      expect(
        lessons.every(
          (h) => const ['module', 'topic', 'section', 'image'].contains(h.type),
        ),
        isTrue,
      );
    });

    test('hostile input does not throw', () async {
      for (final q in ['"', 'a"b', 'NEAR(', '*', 'AND OR NOT', "'; DROP"]) {
        await search.search(q);
      }
    });

    test('recent searches keep the latest ten, newest first', () async {
      var t = DateTime(2027, 3, 1);
      for (var i = 0; i < 12; i++) {
        final repo = SearchRepository(db, clock: FixedClock(t));
        await repo.remember('query $i');
        t = t.add(const Duration(minutes: 1));
      }
      final recent = await search.recent(limit: 20);
      expect(recent.length, 10);
      expect(recent.first, 'query 11');
      expect(recent, isNot(contains('query 0')));
      await search.remember('   ');
      expect((await search.recent(limit: 20)).length, 10);
      await search.clearRecent();
      expect(await search.recent(), isEmpty);
    });
  });

  group('BookmarksRepository', () {
    late AppDatabase db;
    late BookmarksRepository repo;
    setUp(() {
      db = memoryDb();
      repo = BookmarksRepository(db, clock: FixedClock(DateTime(2027, 3, 1)));
    });
    tearDown(() => db.close());

    test('toggle saves then removes', () async {
      expect(await repo.toggle(BookmarksRepository.lesson, 'l-1'), isTrue);
      expect(await repo.isSaved(BookmarksRepository.lesson, 'l-1'), isTrue);
      expect(await repo.toggle(BookmarksRepository.lesson, 'l-1'), isFalse);
      expect(await repo.isSaved(BookmarksRepository.lesson, 'l-1'), isFalse);
    });

    test('saving twice keeps one bookmark', () async {
      await repo.save(BookmarksRepository.lesson, 'l-1');
      await repo.save(BookmarksRepository.lesson, 'l-1');
      expect((await repo.watchAll().first).length, 1);
    });

    test('watchAll lists newest first', () async {
      await BookmarksRepository(
        db,
        clock: FixedClock(DateTime(2027, 3, 1)),
      ).save(BookmarksRepository.lesson, 'old');
      await BookmarksRepository(
        db,
        clock: FixedClock(DateTime(2027, 3, 2)),
      ).save(BookmarksRepository.lesson, 'new');
      final all = await repo.watchAll().first;
      expect([for (final b in all) b.targetId], ['new', 'old']);
    });
  });
}
