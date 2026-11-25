import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

import 'blocks.dart';
import 'code_tokens.dart';
import 'convert_context.dart';

/// Converts HTML (README raw blocks, GitHub-styled Anki fields) into blocks.
///
/// All inline styles, classes and GitHub chrome (anchor icons, SVG) are
/// dropped; only structure and semantics survive.
class HtmlToBlocks {
  HtmlToBlocks(this.ctx, {required this.baseDir, required this.origin});

  final ConvertContext ctx;
  final String baseDir;
  final String origin;

  static const _blockTags = {
    'p',
    'div',
    'section',
    'article',
    'center',
    'details',
    'summary',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'ul',
    'ol',
    'li',
    'pre',
    'table',
    'blockquote',
    'hr',
    'figure',
    'figcaption',
    'dl',
    'dt',
    'dd',
  };
  static const _skipTags = {'svg', 'script', 'style', 'head', 'meta', 'link'};

  List<Block> convert(String html) {
    final fragment = html_parser.parseFragment(html);
    return _blocks(fragment.nodes);
  }

  /// Inline-only conversion (used for inline HTML inside Markdown).
  List<Span> convertInline(String html, {Span style = const Span('')}) {
    final fragment = html_parser.parseFragment(html);
    final out = <Span>[];
    for (final n in fragment.nodes) {
      _inline(n, style, out);
    }
    return out;
  }

  List<Block> _blocks(List<dom.Node> nodes) {
    final out = <Block>[];
    var pending = <Span>[];

    void flush() {
      final spans = normalizeSpans(pending);
      if (spans.isNotEmpty && plainText(spans).trim().isNotEmpty) {
        out.add(ParagraphBlock(spans));
      }
      pending = <Span>[];
    }

    for (final node in nodes) {
      if (node is dom.Element) {
        final tag = node.localName ?? '';
        if (_skipTags.contains(tag)) continue;
        if (tag == 'img') {
          flush();
          out.add(_figure(node, captionNodes: const []));
          continue;
        }
        if (_blockTags.contains(tag)) {
          flush();
          out.addAll(_block(node));
          continue;
        }
      }
      _inline(node, const Span(''), pending);
    }
    flush();
    return out;
  }

  List<Block> _block(dom.Element el) {
    final tag = el.localName!;
    switch (tag) {
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        final spans = normalizeSpans(_inlineChildren(el));
        if (spans.isEmpty) return const [];
        return [HeadingBlock(int.parse(tag.substring(1)), spans)];
      case 'p':
        final imgs = el.querySelectorAll('img');
        if (imgs.isNotEmpty) return _figuresFromParagraph(el, imgs);
        return _blocks(el.nodes);
      case 'ul' || 'ol':
        final items = <List<Block>>[
          for (final li in el.children.where((c) => c.localName == 'li'))
            _blocks(li.nodes),
        ];
        final start = int.tryParse(el.attributes['start'] ?? '') ?? 1;
        return [ListBlock(ordered: tag == 'ol', start: start, items: items)];
      case 'pre':
        return [_code(el)];
      case 'table':
        return [_table(el)];
      case 'blockquote':
        return [QuoteBlock(_blocks(el.nodes))];
      case 'hr':
        return const [RuleBlock()];
      default:
        // div, section, center, details, li, figure, …: recurse.
        if (tag == 'div' &&
            el.querySelector('pre') != null &&
            el.children.length == 1 &&
            el.children.first.localName == 'pre') {
          return [_code(el.children.first, wrapper: el)];
        }
        return _blocks(el.nodes);
    }
  }

  /// `<p align=center><img><br><i><a>Source: …</a></i></p>` → figure(s).
  List<Block> _figuresFromParagraph(dom.Element p, List<dom.Element> imgs) {
    final captionNodes = p.nodes.where((n) {
      if (n is dom.Element) {
        if (n.localName == 'img' || n.localName == 'br') return false;
        if (n.querySelector('img') != null) return false;
      }
      return true;
    }).toList();
    return [
      for (var i = 0; i < imgs.length; i++)
        _figure(
          imgs[i],
          captionNodes: i == imgs.length - 1 ? captionNodes : const [],
        ),
    ];
  }

  FigureBlock _figure(dom.Element img, {required List<dom.Node> captionNodes}) {
    final src = img.attributes['src'] ?? '';
    final imageId = ctx.resolveImage(src, baseDir: baseDir, origin: origin);
    String? sourceTitle;
    String? sourceUrl;
    final captionSpans = <Span>[];
    for (final n in captionNodes) {
      final a = n is dom.Element
          ? (n.localName == 'a' ? n : n.querySelector('a'))
          : null;
      final aText = a?.text.trim() ?? '';
      if (a != null && aText.toLowerCase().startsWith('source')) {
        sourceTitle = aText.replaceFirst(
          RegExp(r'^source\s*:?\s*', caseSensitive: false),
          '',
        );
        sourceUrl = a.attributes['href'];
        continue;
      }
      _inline(n, const Span(''), captionSpans);
    }
    final caption = plainText(normalizeSpans(captionSpans)).trim();
    return FigureBlock(
      imageId: imageId,
      alt: '',
      caption: caption.isEmpty ? null : caption,
      sourceTitle: sourceTitle,
      sourceUrl: sourceUrl,
      originalSrc: src,
    );
  }

  CodeBlock _code(dom.Element pre, {dom.Element? wrapper}) {
    final codeEl = pre.querySelector('code');
    final classes = [...?wrapper?.classes, ...pre.classes, ...?codeEl?.classes];
    String? lang;
    for (final c in classes) {
      final m = RegExp(
        r'^(?:language-|lang-|highlight-source-)([\w+#-]+)$',
      ).firstMatch(c);
      if (m != null) lang = m.group(1);
    }
    final code = pre.text
        .replaceAll('\r\n', '\n')
        .replaceAll(RegExp(r'\s+$'), '');
    return codeBlock(code, lang);
  }

  TableBlock _table(dom.Element table) {
    final rows = table.querySelectorAll('tr');
    final header = <List<Span>>[];
    final body = <List<List<Span>>>[];
    final align = <String>[];
    for (final tr in rows) {
      final cells = tr.children
          .where((c) => c.localName == 'th' || c.localName == 'td')
          .toList();
      final isHeader =
          cells.isNotEmpty && cells.every((c) => c.localName == 'th');
      final converted = [
        for (final c in cells) normalizeSpans(_inlineChildren(c)),
      ];
      if (isHeader && header.isEmpty) {
        header.addAll(converted);
        for (final c in cells) {
          final a =
              c.attributes['align'] ??
              RegExp(
                r'text-align:\s*(\w+)',
              ).firstMatch(c.attributes['style'] ?? '')?.group(1);
          align.add(a ?? 'left');
        }
      } else {
        body.add(converted);
      }
    }
    final cols = [
      header.length,
      for (final r in body) r.length,
    ].fold(0, (a, b) => a > b ? a : b);
    while (align.length < cols) {
      align.add('left');
    }
    return TableBlock(header: header, rows: body, align: align);
  }

  List<Span> _inlineChildren(dom.Element el) {
    final out = <Span>[];
    for (final n in el.nodes) {
      _inline(n, const Span(''), out);
    }
    return out;
  }

  void _inline(dom.Node node, Span style, List<Span> out) {
    if (node is dom.Text) {
      final t = node.data.replaceAll(RegExp(r'\s+'), ' ');
      if (t.isNotEmpty) out.add(style.copyWith(text: fixEmoji(t)));
      return;
    }
    if (node is! dom.Element) return;
    final tag = node.localName ?? '';
    if (_skipTags.contains(tag)) return;
    Span next = style;
    switch (tag) {
      case 'br':
        out.add(style.copyWith(text: '\n'));
        return;
      case 'img':
        // Inline images inside text are rare; keep their alt text.
        final alt = node.attributes['alt'];
        if (alt != null && alt.isNotEmpty && alt.toLowerCase() != 'imgur') {
          out.add(style.copyWith(text: alt));
        }
        return;
      case 'strong' || 'b':
        next = style.copyWith(strong: true);
      case 'em' || 'i':
        next = style.copyWith(em: true);
      case 'code' || 'tt' || 'kbd':
        next = style.copyWith(code: true);
      case 'del' || 's' || 'strike':
        next = style.copyWith(strike: true);
      case 'a':
        final href = node.attributes['href'];
        if (node.classes.contains('anchor') && node.text.trim().isEmpty) return;
        if (href != null && href.isNotEmpty) {
          next = style.copyWith(
            link: ctx.resolveLink(href, baseDir: baseDir, origin: origin),
          );
        }
      default:
        break;
    }
    for (final c in node.nodes) {
      _inline(c, next, out);
    }
  }
}

/// GitHub emoji shortcodes used upstream → plain symbols.
String fixEmoji(String s) => s.replaceAll(':+1:', '✓').replaceAll('👍', '✓');
