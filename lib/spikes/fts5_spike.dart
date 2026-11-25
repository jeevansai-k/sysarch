import 'package:drift/drift.dart';
import 'package:drift/native.dart';

class Fts5SpikeResult {
  Fts5SpikeResult({
    required this.sqliteVersion,
    required this.topTitleForCache,
    required this.prefixHits,
    required this.stemmedHits,
    required this.diacriticHits,
    required this.snippet,
  });

  final String sqliteVersion;
  final String topTitleForCache;
  final int prefixHits;
  final int stemmedHits;
  final int diacriticHits;
  final String snippet;
}

class _SpikeDb extends GeneratedDatabase {
  _SpikeDb(super.executor);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 1;
}

/// Exercises the FTS5 features the app relies on (plan.md §7 "Search").
Future<Fts5SpikeResult> runFts5Spike([QueryExecutor? executor]) async {
  final db = _SpikeDb(executor ?? NativeDatabase.memory());
  try {
    await db.customStatement('''
      CREATE VIRTUAL TABLE search_index USING fts5(
        title, body,
        content_type UNINDEXED, ref_id UNINDEXED, topic_slug UNINDEXED,
        tokenize = 'porter unicode61 remove_diacritics 2'
      )''');
    const rows = [
      [
        'Cache',
        'Caching improves page load times and can reduce the load on servers.',
        'section',
        'cache.overview',
        'cache',
      ],
      [
        'Load balancer',
        'Load balancers distribute incoming client requests.',
        'section',
        'load-balancer.overview',
        'load-balancer',
      ],
      [
        'Cache-aside',
        'The application is responsible for reading and writing from storage.',
        'section',
        'cache.cache-aside',
        'cache',
      ],
      [
        'Café notes',
        'User note about a café that caches espresso.',
        'note',
        'note-1',
        '',
      ],
    ];
    for (final r in rows) {
      await db.customInsert(
        'INSERT INTO search_index(title, body, content_type, ref_id, topic_slug) VALUES (?, ?, ?, ?, ?)',
        variables: [for (final v in r) Variable.withString(v)],
      );
    }
    final version =
        (await db.customSelect('SELECT sqlite_version() AS v').getSingle())
            .read<String>('v');
    Future<List<QueryRow>> q(String match) => db
        .customSelect(
          "SELECT title, snippet(search_index, 1, '[', ']', '…', 8) AS snip "
          'FROM search_index WHERE search_index MATCH ? '
          'ORDER BY bm25(search_index, 10.0, 1.0)',
          variables: [Variable.withString(match)],
        )
        .get();
    final cache = await q('"cache"');
    final prefix = await q('"cach"*');
    final stemmed = await q('"balancing"');
    final diacritics = await q('"cafe" AND "espresso"');
    final load = await q('"load"');
    return Fts5SpikeResult(
      sqliteVersion: version,
      topTitleForCache: cache.first.read<String>('title'),
      prefixHits: prefix.length,
      stemmedHits: stemmed.length,
      diacriticHits: diacritics.length,
      snippet: load.first.read<String>('snip').toLowerCase(),
    );
  } finally {
    await db.close();
  }
}
