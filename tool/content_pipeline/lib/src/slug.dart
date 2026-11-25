/// GitHub-compatible heading anchors.
///
/// GitHub lowercases the heading text, drops punctuation (keeping letters,
/// digits, spaces, `-` and `_`), turns spaces into `-`, and de-duplicates
/// repeats in document order with `-1`, `-2`, ….
String githubSlug(String text) {
  final lower = text.trim().toLowerCase();
  final kept = lower.replaceAll(
    RegExp(r'[^\p{L}\p{N}\p{M} _-]', unicode: true),
    '',
  );
  return kept.replaceAll(' ', '-');
}

/// De-duplicating slugger (one per document).
class Slugger {
  final _seen = <String, int>{};

  String slug(String text) {
    final base = githubSlug(text);
    final n = _seen[base];
    if (n == null) {
      _seen[base] = 1;
      return base;
    }
    _seen[base] = n + 1;
    return '$base-$n';
  }
}

/// A compact, readable ID segment (no leading/trailing or repeated dashes).
String idSlug(String text) {
  final s = githubSlug(text)
      .replaceAll('_', '-')
      .replaceAll(RegExp('-{2,}'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
  return s.isEmpty ? 'untitled' : s;
}
