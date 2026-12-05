import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../db/app_database.dart';

/// What a search may return. [all] searches everything.
enum SearchScope {
  all('All'),
  lessons('Lessons'),
  cards('Cards'),
  practice('Practice'),
  notes('Notes');

  const SearchScope(this.label);
  final String label;

  /// Index content types included in this scope.
  List<String> get types => switch (this) {
    SearchScope.all => const [
      'module',
      'topic',
      'section',
      'image',
      'card',
      'exercise',
      'glossary',
      'note',
    ],
    SearchScope.lessons => const ['module', 'topic', 'section', 'image'],
    SearchScope.cards => const ['card', 'glossary'],
    SearchScope.practice => const ['exercise'],
    SearchScope.notes => const ['note'],
  };
}

/// One search result. [snippet] marks matched words between
/// [SearchHit.matchStart] and [SearchHit.matchEnd] characters.
class SearchHit {
  const SearchHit({
    required this.type,
    required this.refId,
    required this.topicId,
    required this.title,
    required this.snippet,
  });

  final String type;
  final String refId;
  final String topicId;
  final String title;
  final String snippet;

  static const matchStart = '\u0002';
  static const matchEnd = '\u0003';

  /// The snippet split into (text, isMatch) runs for rendering.
  List<(String, bool)> get snippetRuns {
    final runs = <(String, bool)>[];
    var rest = snippet;
    while (rest.isNotEmpty) {
      final s = rest.indexOf(matchStart);
      if (s < 0) {
        runs.add((rest, false));
        break;
      }
      if (s > 0) runs.add((rest.substring(0, s), false));
      final e = rest.indexOf(matchEnd, s + 1);
      if (e < 0) {
        runs.add((rest.substring(s + 1), true));
        break;
      }
      runs.add((rest.substring(s + 1, e), true));
      rest = rest.substring(e + 1);
    }
    return runs;
  }
}

/// Full-text search over lessons, cards, exercises and notes (FTS5), plus
/// recent searches.
class SearchRepository {
  SearchRepository(this.db, {this.clock = const SystemClock()});

  final AppDatabase db;
  final Clock clock;

  static const _maxTerms = 8;
  static const _maxRecent = 10;

  /// Turns free text into a safe FTS5 query: each word is quoted (so
  /// operators and punctuation can't break the syntax) and the last word
  /// matches as a prefix, for search-as-you-type. Returns null if the text
  /// has no searchable words.
  static String? buildQuery(String input) {
    final words = RegExp(r'[\p{L}\p{N}]+', unicode: true)
        .allMatches(input.toLowerCase())
        .map((m) => m.group(0)!)
        .take(_maxTerms)
        .toList();
    if (words.isEmpty) return null;
    final quoted = [for (final w in words) '"$w"'];
    quoted[quoted.length - 1] = '${quoted.last}*';
    return quoted.join(' ');
  }

  Future<List<SearchHit>> search(
    String input, {
    SearchScope scope = SearchScope.all,
    int limit = 50,
  }) async {
    final query = buildQuery(input);
    if (query == null) return const [];
    final types = scope.types;
    final placeholders = List.filled(types.length, '?').join(', ');
    final rows = await db
        .customSelect(
          'SELECT content_type, ref_id, topic_id, title, '
          "snippet(search_index, 1, char(2), char(3), '…', 14) AS snip "
          'FROM search_index '
          'WHERE search_index MATCH ? AND content_type IN ($placeholders) '
          'ORDER BY bm25(search_index, 8.0, 1.0) '
          'LIMIT ?',
          variables: [
            Variable.withString(query),
            for (final t in types) Variable.withString(t),
            Variable.withInt(limit),
          ],
          readsFrom: {db.notes},
        )
        .get();
    return [
      for (final r in rows)
        SearchHit(
          type: r.read<String>('content_type'),
          refId: r.read<String>('ref_id'),
          topicId: r.read<String>('topic_id'),
          title: r.read<String>('title'),
          snippet: r.read<String>('snip'),
        ),
    ];
  }

  /// Module ID an exercise belongs to, for navigation.
  Future<String?> moduleForExercise(String exerciseId) async {
    final row = await (db.select(
      db.exercises,
    )..where((t) => t.id.equals(exerciseId))).getSingleOrNull();
    return row?.moduleId;
  }

  /// Most recent searches first.
  Future<List<String>> recent({int limit = 8}) async {
    final rows =
        await (db.select(db.recentSearches)
              ..orderBy([(t) => OrderingTerm.desc(t.lastUsedAt)])
              ..limit(limit))
            .get();
    return [for (final r in rows) r.query];
  }

  /// Remembers a search the user acted on, keeping only the latest few.
  Future<void> remember(String input) async {
    final q = input.trim();
    if (q.isEmpty || buildQuery(q) == null) return;
    await db
        .into(db.recentSearches)
        .insertOnConflictUpdate(
          RecentSearchesCompanion.insert(query: q, lastUsedAt: clock.now()),
        );
    final keep = await recent(limit: _maxRecent);
    await (db.delete(
      db.recentSearches,
    )..where((t) => t.query.isNotIn(keep))).go();
  }

  Future<void> clearRecent() => db.delete(db.recentSearches).go();
}
