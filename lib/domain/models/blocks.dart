import 'package:flutter/foundation.dart';

/// Immutable content blocks, parsed from the pipeline's JSON schema
/// (tool/content_pipeline/lib/src/blocks.dart). Unknown block types are
/// skipped so older app versions survive newer content.

typedef JsonMap = Map<String, Object?>;

@immutable
sealed class LinkTarget {
  const LinkTarget();

  static LinkTarget? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = json['kind'];
    switch (kind) {
      case 'url':
        return UrlLink(json['url'] as String);
      case 'topic':
        return TopicLink(json['id'] as String);
      case 'section':
        return SectionLink(json['id'] as String);
      case 'exercise':
        return ExerciseLink(json['id'] as String);
      case 'route':
        return RouteLink(json['path'] as String);
    }
    return null;
  }
}

class UrlLink extends LinkTarget {
  const UrlLink(this.url);
  final String url;
}

class TopicLink extends LinkTarget {
  const TopicLink(this.topicId);
  final String topicId;
}

class SectionLink extends LinkTarget {
  const SectionLink(this.sectionId);
  final String sectionId;

  /// Section IDs are `<topicId>.<slug>`.
  String get topicId => sectionId.split('.').first;
}

class ExerciseLink extends LinkTarget {
  const ExerciseLink(this.exerciseId);
  final String exerciseId;
}

class RouteLink extends LinkTarget {
  const RouteLink(this.path);
  final String path;
}

@immutable
class TextRun {
  const TextRun(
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

  factory TextRun.fromJson(JsonMap j) => TextRun(
    j['text'] as String? ?? '',
    strong: j['strong'] == true,
    em: j['em'] == true,
    code: j['code'] == true,
    strike: j['strike'] == true,
    link: LinkTarget.fromJson(j['link']),
  );
}

List<TextRun> _runs(Object? list) => [
  for (final r in (list as List? ?? const []))
    TextRun.fromJson((r as Map).cast()),
];

String runsText(List<TextRun> runs) => runs.map((r) => r.text).join();

@immutable
sealed class ContentBlock {
  const ContentBlock();

  /// Plain text (for semantics, search snippets and tests).
  String get plainText;

  static List<ContentBlock> listFromJson(Object? list) {
    final out = <ContentBlock>[];
    for (final item in (list as List? ?? const [])) {
      final b = fromJson((item as Map).cast());
      if (b != null) out.add(b);
    }
    return out;
  }

  static ContentBlock? fromJson(JsonMap j) {
    switch (j['type']) {
      case 'heading':
        return HeadingBlock(j['level'] as int? ?? 2, _runs(j['spans']));
      case 'paragraph':
        return ParagraphBlock(_runs(j['spans']));
      case 'list':
        return ListBlock(
          ordered: j['ordered'] == true,
          start: j['start'] as int? ?? 1,
          items: [
            for (final item in (j['items'] as List? ?? const []))
              listFromJson(item),
          ],
        );
      case 'code':
        return CodeBlock(
          code: j['code'] as String? ?? '',
          language: j['lang'] as String?,
          tokens: j['tokens'] == null
              ? null
              : [
                  for (final t in j['tokens'] as List)
                    CodeToken(
                      (t as Map)['text'] as String,
                      t['kind'] as String?,
                    ),
                ],
        );
      case 'table':
        List<List<TextRun>> row(Object? cells) => [
          for (final c in (cells as List? ?? const [])) _runs(c),
        ];
        return TableBlock(
          header: row(j['header']),
          rows: [for (final r in (j['rows'] as List? ?? const [])) row(r)],
          align: [
            for (final a in (j['align'] as List? ?? const [])) a as String,
          ],
        );
      case 'figure':
        final source = j['source'] as Map?;
        return FigureBlock(
          imageId: j['image'] as String?,
          alt: j['alt'] as String? ?? 'Diagram',
          caption: j['caption'] as String?,
          sourceTitle: source?['title'] as String?,
          sourceUrl: source?['url'] as String?,
        );
      case 'quote':
        return QuoteBlock(listFromJson(j['blocks']));
      case 'rule':
        return const RuleBlock();
    }
    return null;
  }
}

class HeadingBlock extends ContentBlock {
  const HeadingBlock(this.level, this.runs);
  final int level;
  final List<TextRun> runs;
  @override
  String get plainText => runsText(runs);
}

class ParagraphBlock extends ContentBlock {
  const ParagraphBlock(this.runs);
  final List<TextRun> runs;
  @override
  String get plainText => runsText(runs);
}

class ListBlock extends ContentBlock {
  const ListBlock({required this.ordered, required this.items, this.start = 1});
  final bool ordered;
  final int start;
  final List<List<ContentBlock>> items;
  @override
  String get plainText =>
      items.map((i) => i.map((b) => b.plainText).join(' ')).join('\n');
}

class CodeToken {
  const CodeToken(this.text, this.kind);
  final String text;
  final String? kind;
}

class CodeBlock extends ContentBlock {
  const CodeBlock({required this.code, this.language, this.tokens});
  final String code;
  final String? language;
  final List<CodeToken>? tokens;
  @override
  String get plainText => code;
}

class TableBlock extends ContentBlock {
  const TableBlock({
    required this.header,
    required this.rows,
    required this.align,
  });
  final List<List<TextRun>> header;
  final List<List<List<TextRun>>> rows;
  final List<String> align;

  int get columnCount => [
    header.length,
    for (final r in rows) r.length,
  ].fold(0, (a, b) => a > b ? a : b);

  @override
  String get plainText => [
    header.map(runsText).join(' | '),
    for (final r in rows) r.map(runsText).join(' | '),
  ].join('\n');
}

class FigureBlock extends ContentBlock {
  const FigureBlock({
    required this.imageId,
    required this.alt,
    this.caption,
    this.sourceTitle,
    this.sourceUrl,
  });
  final String? imageId;
  final String alt;
  final String? caption;
  final String? sourceTitle;
  final String? sourceUrl;
  @override
  String get plainText => caption ?? alt;
}

class QuoteBlock extends ContentBlock {
  const QuoteBlock(this.blocks);
  final List<ContentBlock> blocks;
  @override
  String get plainText => blocks.map((b) => b.plainText).join('\n');
}

class RuleBlock extends ContentBlock {
  const RuleBlock();
  @override
  String get plainText => '';
}
