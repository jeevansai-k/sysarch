import 'package:highlight/highlight.dart' show Node, highlight;
import 'package:highlight/languages/all.dart' show allLanguages;

import 'blocks.dart';

const _langAliases = {
  'py': 'python',
  'sh': 'bash',
  'shell': 'bash',
  'js': 'javascript',
};

/// Builds a code block, pre-tokenizing it at build time so the app needs no
/// syntax highlighter. Unknown or missing languages get no tokens.
CodeBlock codeBlock(String code, String? lang) {
  final language = lang == null
      ? null
      : (_langAliases[lang] ?? lang).toLowerCase();
  List<CodeToken>? tokens;
  if (language != null && allLanguages.containsKey(language)) {
    final result = highlight.parse(code, language: language);
    tokens = _merge(_flatten(result.nodes ?? const [], null));
  }
  return CodeBlock(code: code, lang: language, tokens: tokens);
}

List<CodeToken> _flatten(List<Node> nodes, String? inherited) {
  final out = <CodeToken>[];
  for (final n in nodes) {
    final kind = n.className ?? inherited;
    if (n.value != null) out.add(CodeToken(n.value!, kind));
    if (n.children != null) out.addAll(_flatten(n.children!, kind));
  }
  return out;
}

List<CodeToken> _merge(List<CodeToken> tokens) {
  final out = <CodeToken>[];
  for (final t in tokens) {
    if (t.text.isEmpty) continue;
    if (out.isNotEmpty && out.last.kind == t.kind) {
      out[out.length - 1] = CodeToken(out.last.text + t.text, t.kind);
    } else {
      out.add(t);
    }
  }
  return out;
}
