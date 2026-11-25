import 'package:markdown/markdown.dart' as md;

import 'blocks.dart';
import 'code_tokens.dart';
import 'convert_context.dart';
import 'html_blocks.dart';

/// Parses Markdown into top-level AST nodes (GitHub-flavored, raw HTML kept).
List<md.Node> parseMarkdown(String source) {
  final doc = md.Document(
    extensionSet: md.ExtensionSet.gitHubFlavored,
    encodeHtml: false,
  );
  return doc.parseLines(source.replaceAll('\r\n', '\n').split('\n'));
}

/// Text content of a Markdown node (for headings).
String mdText(md.Node node) => switch (node) {
  md.Text(:final text) => text,
  md.Element(:final children) => (children ?? const []).map(mdText).join(),
  _ => node.textContent,
};

/// Converts Markdown AST nodes into blocks.
class MdToBlocks {
  MdToBlocks(this.ctx, {required this.baseDir, required this.origin})
    : _html = HtmlToBlocks(ctx, baseDir: baseDir, origin: origin);

  final ConvertContext ctx;
  final String baseDir;
  final String origin;
  final HtmlToBlocks _html;

  static const _blockTags = {
    'p',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'ul',
    'ol',
    'pre',
    'blockquote',
    'hr',
    'table',
  };

  /// [headingShift] adds to heading levels (e.g. -1 to turn H2 into H1).
  List<Block> convert(List<md.Node> nodes, {int headingShift = 0}) {
    final out = <Block>[];
    var pending = <Span>[];
    void flush() {
      final spans = normalizeSpans(pending);
      if (spans.isNotEmpty) out.add(ParagraphBlock(spans));
      pending = <Span>[];
    }

    for (final n in nodes) {
      if (n is md.Element && _blockTags.contains(n.tag)) {
        flush();
        out.addAll(_block(n, headingShift));
      } else if (n is md.Text && _looksLikeHtmlBlock(n.text)) {
        flush();
        out.addAll(_html.convert(n.text));
      } else {
        _inline(n, const Span(''), pending);
      }
    }
    flush();
    return out;
  }

  static bool _looksLikeHtmlBlock(String t) => RegExp(
    r'^\s*<(p|div|table|img|center|details|br|hr|h\d)\b',
    caseSensitive: false,
  ).hasMatch(t);

  List<Block> _block(md.Element el, int headingShift) {
    switch (el.tag) {
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        final level = (int.parse(el.tag.substring(1)) + headingShift).clamp(
          1,
          6,
        );
        return [HeadingBlock(level, normalizeSpans(_inlineChildren(el)))];
      case 'p':
        final figures = _figureParagraph(el);
        if (figures != null) return figures;
        final spans = normalizeSpans(_inlineChildren(el));
        return spans.isEmpty ? const [] : [ParagraphBlock(spans)];
      case 'ul' || 'ol':
        final items = <List<Block>>[];
        for (final li
            in (el.children ?? const <md.Node>[]).whereType<md.Element>()) {
          final kids = li.children ?? const <md.Node>[];
          final hasBlocks = kids.any(
            (k) =>
                (k is md.Element && _blockTags.contains(k.tag)) ||
                (k is md.Text && _looksLikeHtmlBlock(k.text)),
          );
          if (hasBlocks) {
            items.add(convert(kids, headingShift: headingShift));
          } else {
            final spans = <Span>[];
            for (final k in kids) {
              _inline(k, const Span(''), spans);
            }
            final norm = normalizeSpans(spans);
            items.add(norm.isEmpty ? const [] : [ParagraphBlock(norm)]);
          }
        }
        final start = int.tryParse(el.attributes['start'] ?? '') ?? 1;
        return [ListBlock(ordered: el.tag == 'ol', start: start, items: items)];
      case 'pre':
        final codeEl = (el.children ?? const [])
            .whereType<md.Element>()
            .firstOrNull;
        final cls = codeEl?.attributes['class'] ?? '';
        final lang = RegExp(r'language-([\w+#-]+)').firstMatch(cls)?.group(1);
        final code = (codeEl ?? el).textContent.replaceAll(RegExp(r'\s+$'), '');
        return [codeBlock(code, lang)];
      case 'blockquote':
        return [
          QuoteBlock(
            convert(el.children ?? const [], headingShift: headingShift),
          ),
        ];
      case 'hr':
        return const [RuleBlock()];
      case 'table':
        return [_table(el)];
      default:
        return const [];
    }
  }

  /// A paragraph that is just image(s) (optionally linked) becomes figures.
  List<Block>? _figureParagraph(md.Element p) {
    final kids = (p.children ?? const <md.Node>[])
        .where((k) => !(k is md.Text && k.text.trim().isEmpty))
        .where((k) => !(k is md.Element && k.tag == 'br'))
        .toList();
    if (kids.isEmpty) return null;
    md.Element? imgOf(md.Node k) {
      if (k is md.Element && k.tag == 'img') return k;
      if (k is md.Element && k.tag == 'a') {
        final inner = (k.children ?? const [])
            .where((c) => !(c is md.Text && c.text.trim().isEmpty))
            .toList();
        if (inner.length == 1 &&
            inner.first is md.Element &&
            (inner.first as md.Element).tag == 'img') {
          return inner.first as md.Element;
        }
      }
      return null;
    }

    final imgs = kids.map(imgOf).toList();
    if (imgs.any((i) => i == null)) return null;
    return [
      for (final img in imgs.cast<md.Element>())
        FigureBlock(
          imageId: ctx.resolveImage(
            img.attributes['src'] ?? '',
            baseDir: baseDir,
            origin: origin,
          ),
          alt: '',
          caption: _caption(img.attributes['alt']),
          originalSrc: img.attributes['src'],
        ),
    ];
  }

  static String? _caption(String? alt) {
    if (alt == null) return null;
    final a = alt.trim();
    if (a.isEmpty || a.toLowerCase() == 'imgur') return null;
    return a;
  }

  TableBlock _table(md.Element table) {
    final header = <List<Span>>[];
    final rows = <List<List<Span>>>[];
    final align = <String>[];
    for (final section
        in (table.children ?? const []).whereType<md.Element>()) {
      for (final tr in (section.children ?? const []).whereType<md.Element>()) {
        final cells = (tr.children ?? const [])
            .whereType<md.Element>()
            .toList();
        final converted = [
          for (final c in cells) normalizeSpans(_inlineChildren(c)),
        ];
        if (section.tag == 'thead') {
          header.addAll(converted);
          for (final c in cells) {
            final style = c.attributes['style'] ?? c.attributes['align'] ?? '';
            align.add(
              RegExp(r'(left|right|center)').firstMatch(style)?.group(1) ??
                  'left',
            );
          }
        } else {
          rows.add(converted);
        }
      }
    }
    return TableBlock(header: header, rows: rows, align: align);
  }

  List<Span> _inlineChildren(md.Element el) {
    final out = <Span>[];
    for (final n in el.children ?? const <md.Node>[]) {
      _inline(n, const Span(''), out);
    }
    return out;
  }

  void _inline(md.Node node, Span style, List<Span> out) {
    if (node is md.Text) {
      final t = node.text;
      if (t.contains('<') || t.contains('&')) {
        out.addAll(_html.convertInline(t, style: style));
      } else {
        out.add(
          style.copyWith(text: fixEmoji(t.replaceAll(RegExp(r'\s+'), ' '))),
        );
      }
      return;
    }
    if (node is! md.Element) {
      out.add(style.copyWith(text: node.textContent));
      return;
    }
    switch (node.tag) {
      case 'br':
        out.add(style.copyWith(text: '\n'));
        return;
      case 'img':
        final alt = _caption(node.attributes['alt']);
        if (alt != null) out.add(style.copyWith(text: alt));
        return;
      case 'code':
        out.add(style.copyWith(text: node.textContent, code: true));
        return;
      case 'strong':
        style = style.copyWith(strong: true);
      case 'em':
        style = style.copyWith(em: true);
      case 'del':
        style = style.copyWith(strike: true);
      case 'a':
        final href = node.attributes['href'];
        if (href != null && href.isNotEmpty) {
          style = style.copyWith(
            link: ctx.resolveLink(href, baseDir: baseDir, origin: origin),
          );
        }
      case 'input':
        return; // task-list checkboxes
      default:
        break;
    }
    for (final c in node.children ?? const <md.Node>[]) {
      _inline(c, style, out);
    }
  }
}
