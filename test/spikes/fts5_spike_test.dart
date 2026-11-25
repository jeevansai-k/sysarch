// Spike B (plan.md §16): SQLite FTS5 through Drift on the host platform.
// integration_test/fts5_platform_test.dart repeats this on each target OS.

import 'package:flutter_test/flutter_test.dart';

import 'package:sysarch/spikes/fts5_spike.dart';

void main() {
  test(
    'FTS5 works with porter + unicode61, bm25 weights and snippets',
    () async {
      final result = await runFts5Spike();
      expect(result.sqliteVersion, isNotEmpty);
      expect(result.topTitleForCache, 'Cache');
      expect(result.prefixHits, greaterThanOrEqualTo(2));
      expect(result.stemmedHits, greaterThanOrEqualTo(1));
      expect(result.diacriticHits, 1);
      expect(result.snippet, contains('[load]'));
    },
  );
}
