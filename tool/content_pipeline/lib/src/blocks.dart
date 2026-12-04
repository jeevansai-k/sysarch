/// The block schema shared by lessons, cards and exercises (plan.md §6.1).
///
/// Every class serializes to plain JSON with a stable key order so the
/// pipeline output is byte-for-byte reproducible.
library;

typedef Json = Map<String, Object?>;

/// Where a link points. Internal links are resolved at build time.
sealed class LinkTarget {
  const LinkTarget();
  Json toJson();
}

class UrlTarget extends LinkTarget {
  const UrlTarget(this.url);
  final String url;
  @override
  Json toJson() => {'kind': 'url', 'url': url};
}

class TopicTarget extends LinkTarget {
  const TopicTarget(this.id);
  final String id;
  @override
  Json toJson() => {'kind': 'topic', 'id': id};
}

class SectionTarget extends LinkTarget {
  const SectionTarget(this.id);
  final String id;
  @override
  Json toJson() => {'kind': 'section', 'id': id};
}

class ExerciseTarget extends LinkTarget {
  const ExerciseTarget(this.id);
  final String id;
  @override
  Json toJson() => {'kind': 'exercise', 'id': id};
}

/// An in-app route (for README parts that are not lessons, e.g. the index).
class RouteTarget extends LinkTarget {
  const RouteTarget(this.path);
  final String path;
  @override
  Json toJson() => {'kind': 'route', 'path': path};
}

/// A run of inline text with uniform style.
class Span {
  const Span(
    this.text, {
    this.strong = false,
    this.em = false,
    this.code = false,
    this.strike = false,
    this.link,
  });

  final String text;
  final bool strong;
  final bool em;
  final bool code;
  final bool strike;
  final LinkTarget? link;

  Span copyWith({
    String? text,
    bool? strong,
    bool? em,
    bool? code,
    bool? strike,
    LinkTarget? link,
  }) => Span(
    text ?? this.text,
    strong: strong ?? this.strong,
    em: em ?? this.em,
    code: code ?? this.code,
    strike: strike ?? this.strike,
    link: link ?? this.link,
  );

  bool sameStyle(Span o) =>
      strong == o.strong &&
      em == o.em &&
      code == o.code &&
      strike == o.strike &&
      _sameLink(link, o.link);

  static bool _sameLink(LinkTarget? a, LinkTarget? b) {
    if (a == null || b == null) return a == b;
    return _jsonEq(a.toJson(), b.toJson());
  }

  Json toJson() => {
    'text': text,
    if (strong) 'strong': true,
    if (em) 'em': true,
    if (code) 'code': true,
    if (strike) 'strike': true,
    if (link != null) 'link': link!.toJson(),
  };
}

bool _jsonEq(Json a, Json b) =>
    a.length == b.length && a.keys.every((k) => '${a[k]}' == '${b[k]}');

/// Merges adjacent spans with identical style and trims outer whitespace.
List<Span> normalizeSpans(List<Span> spans, {bool trim = true}) {
  final out = <Span>[];
  for (final s in spans) {
    if (s.text.isEmpty) continue;
    if (out.isNotEmpty && out.last.sameStyle(s)) {
      out[out.length - 1] = out.last.copyWith(text: out.last.text + s.text);
    } else {
      out.add(s);
    }
  }
  if (trim && out.isNotEmpty) {
    out[0] = out[0].copyWith(text: out[0].text.trimLeft());
    final last = out.length - 1;
    out[last] = out[last].copyWith(text: out[last].text.trimRight());
    out.removeWhere((s) => s.text.isEmpty);
  }
  return out;
}

String plainText(List<Span> spans) => spans.map((s) => s.text).join();

sealed class Block {
  const Block();
  String get type;
  Json toJson();

  /// Plain text for search indexing and derived content.
  String get text;
}

class HeadingBlock extends Block {
  const HeadingBlock(this.level, this.spans);
  final int level;
  final List<Span> spans;
  @override
  String get type => 'heading';
  @override
  String get text => plainText(spans);
  @override
  Json toJson() => {
    'type': type,
    'level': level,
    'spans': [for (final s in spans) s.toJson()],
  };
}

class ParagraphBlock extends Block {
  const ParagraphBlock(this.spans);
  final List<Span> spans;
  @override
  String get type => 'paragraph';
  @override
  String get text => plainText(spans);
  @override
  Json toJson() => {
    'type': type,
    'spans': [for (final s in spans) s.toJson()],
  };
}

class ListBlock extends Block {
  const ListBlock({required this.ordered, required this.items, this.start = 1});
  final bool ordered;
  final int start;
  final List<List<Block>> items;
  @override
  String get type => 'list';
  @override
  String get text =>
      items.map((i) => i.map((b) => b.text).join('\n')).join('\n');
  @override
  Json toJson() => {
    'type': type,
    'ordered': ordered,
    if (ordered && start != 1) 'start': start,
    'items': [
      for (final item in items) [for (final b in item) b.toJson()],
    ],
  };
}

class CodeToken {
  const CodeToken(this.text, [this.kind]);
  final String text;
  final String? kind;
  Json toJson() => {'text': text, if (kind != null) 'kind': kind};
}

class CodeBlock extends Block {
  const CodeBlock({required this.code, this.lang, this.tokens});
  final String code;
  final String? lang;
  final List<CodeToken>? tokens;
  @override
  String get type => 'code';
  @override
  String get text => code;
  @override
  Json toJson() => {
    'type': type,
    if (lang != null) 'lang': lang,
    'code': code,
    if (tokens != null) 'tokens': [for (final t in tokens!) t.toJson()],
  };
}

class TableBlock extends Block {
  const TableBlock({
    required this.header,
    required this.rows,
    required this.align,
  });
  final List<List<Span>> header;
  final List<List<List<Span>>> rows;
  final List<String> align;
  @override
  String get type => 'table';
  @override
  String get text => [
    header.map(plainText).join(' | '),
    for (final r in rows) r.map(plainText).join(' | '),
  ].join('\n');
  @override
  Json toJson() => {
    'type': type,
    'align': align,
    'header': [
      for (final c in header) [for (final s in c) s.toJson()],
    ],
    'rows': [
      for (final r in rows)
        [
          for (final c in r) [for (final s in c) s.toJson()],
        ],
    ],
  };
}

class FigureBlock extends Block {
  const FigureBlock({
    required this.imageId,
    required this.alt,
    this.caption,
    this.sourceTitle,
    this.sourceUrl,
    this.originalSrc,
  });

  /// Null when the image is not available offline (see content report).
  final String? imageId;
  final String alt;
  final String? caption;
  final String? sourceTitle;
  final String? sourceUrl;

  /// Original `src`, kept for the report only (not emitted).
  final String? originalSrc;

  FigureBlock withAlt(String alt) => FigureBlock(
    imageId: imageId,
    alt: alt,
    caption: caption,
    sourceTitle: sourceTitle,
    sourceUrl: sourceUrl,
    originalSrc: originalSrc,
  );

  @override
  String get type => 'figure';
  @override
  String get text => [?caption, ?sourceTitle].join(' ');
  @override
  Json toJson() => {
    'type': type,
    'image': imageId,
    'alt': alt,
    if (caption != null) 'caption': caption,
    if (sourceTitle != null || sourceUrl != null)
      'source': {
        if (sourceTitle != null) 'title': sourceTitle,
        if (sourceUrl != null) 'url': sourceUrl,
      },
  };
}

class QuoteBlock extends Block {
  const QuoteBlock(this.blocks);
  final List<Block> blocks;
  @override
  String get type => 'quote';
  @override
  String get text => blocks.map((b) => b.text).join('\n');
  @override
  Json toJson() => {
    'type': type,
    'blocks': [for (final b in blocks) b.toJson()],
  };
}

class RuleBlock extends Block {
  const RuleBlock();
  @override
  String get type => 'rule';
  @override
  String get text => '';
  @override
  Json toJson() => {'type': type};
}

/// Visits every block, including nested ones.
Iterable<Block> walkBlocks(Iterable<Block> blocks) sync* {
  for (final b in blocks) {
    yield b;
    switch (b) {
      case ListBlock(:final items):
        for (final i in items) {
          yield* walkBlocks(i);
        }
      case QuoteBlock(:final blocks):
        yield* walkBlocks(blocks);
      case CalloutBlock(:final blocks):
        yield* walkBlocks(blocks);
      case CheckBlock(:final prompt, :final explanation):
        yield* walkBlocks(prompt);
        yield* walkBlocks(explanation);
      default:
        break;
    }
  }
}

/// Visits every span in [blocks] (paragraphs, headings, lists, tables).
Iterable<Span> walkSpans(Iterable<Block> blocks) sync* {
  for (final b in walkBlocks(blocks)) {
    switch (b) {
      case ParagraphBlock(:final spans) || HeadingBlock(:final spans):
        yield* spans;
      case TableBlock(:final header, :final rows):
        for (final c in header) {
          yield* c;
        }
        for (final r in rows) {
          for (final c in r) {
            yield* c;
          }
        }
      default:
        break;
    }
  }
}

/// Rebuilds [blocks], mapping every figure through [f].
List<Block> mapFigures(
  List<Block> blocks,
  FigureBlock Function(FigureBlock) f,
) {
  return [
    for (final b in blocks)
      switch (b) {
        FigureBlock() => f(b),
        ListBlock(:final ordered, :final start, :final items) => ListBlock(
          ordered: ordered,
          start: start,
          items: [for (final i in items) mapFigures(i, f)],
        ),
        QuoteBlock(:final blocks) => QuoteBlock(mapFigures(blocks, f)),
        _ => b,
      },
  ];
}

int wordCount(String s) => RegExp(
  r"[\p{L}\p{N}][\p{L}\p{N}'’\-]*",
  unicode: true,
).allMatches(s).length;

/// A "Check yourself" question placed between teaching sections.
/// [style] is `recall` (think, then reveal) or `choice` (pick one option).
class CheckBlock extends Block {
  const CheckBlock({
    required this.style,
    required this.prompt,
    required this.explanation,
    this.options = const [],
    this.answer,
  });
  final String style;
  final List<Block> prompt;
  final List<List<Span>> options;
  final int? answer;
  final List<Block> explanation;

  @override
  String get type => 'check';
  @override
  String get text => [
    for (final b in prompt) b.text,
    for (final o in options) plainText(o),
    for (final b in explanation) b.text,
  ].join(' ');
  @override
  Json toJson() => {
    'type': type,
    'style': style,
    'prompt': [for (final b in prompt) b.toJson()],
    if (options.isNotEmpty)
      'options': [
        for (final o in options) [for (final s in o) s.toJson()],
      ],
    'answer': ?answer,
    'explanation': [for (final b in explanation) b.toJson()],
  };
}

/// A highlighted box: note, tip, pitfall, numbers, tradeoff, example,
/// definition or interview.
class CalloutBlock extends Block {
  const CalloutBlock({required this.kind, required this.blocks, this.title});
  static const kinds = {
    'note',
    'tip',
    'pitfall',
    'numbers',
    'tradeoff',
    'example',
    'definition',
    'interview',
  };
  final String kind;
  final String? title;
  final List<Block> blocks;
  @override
  String get type => 'callout';
  @override
  String get text => [?title, for (final b in blocks) b.text].join(' ');
  @override
  Json toJson() => {
    'type': type,
    'kind': kind,
    'title': ?title,
    'blocks': [for (final b in blocks) b.toJson()],
  };
}

/// An original architecture diagram drawn natively by the app: nodes on a
/// grid (row, col) joined by labelled arrows, optionally boxed in groups.
class DiagramBlock extends Block {
  const DiagramBlock({
    required this.nodes,
    required this.edges,
    required this.alt,
    this.groups = const [],
    this.caption,
  });
  static const nodeKinds = {
    'client',
    'service',
    'db',
    'cache',
    'queue',
    'store',
    'lb',
    'cdn',
    'external',
    'note',
  };
  final List<Json> nodes;
  final List<Json> edges;
  final List<Json> groups;
  final String alt;
  final String? caption;
  @override
  String get type => 'diagram';
  @override
  String get text => [alt, ?caption].join(' ');
  @override
  Json toJson() => {
    'type': type,
    'alt': alt,
    'caption': ?caption,
    'nodes': nodes,
    'edges': edges,
    if (groups.isNotEmpty) 'groups': groups,
  };
}
