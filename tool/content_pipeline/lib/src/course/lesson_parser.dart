import 'package:markdown/markdown.dart' as md;
import 'package:yaml/yaml.dart';

import '../blocks.dart';
import '../convert_context.dart';
import '../markdown_blocks.dart';
import '../slug.dart';
import 'model.dart';

/// Splits `---` YAML front matter from a Markdown body.
(YamlMap, String) splitFrontMatter(String text, String where) {
  final t = text.replaceAll('\r\n', '\n');
  if (!t.startsWith('---\n')) return (YamlMap(), t);
  final end = t.indexOf('\n---\n', 4);
  if (end < 0) throw FormatException('$where: unterminated front matter');
  final meta = loadYaml(t.substring(4, end));
  return (meta is YamlMap ? meta : YamlMap(), t.substring(end + 5));
}

/// Link and image resolution for course Markdown.
///
/// Links: `lesson:1.2.3` → that lesson, `module:1.2` → the module page,
/// `http(s)://…` → external. Images are not used (diagrams are native).
class CourseContext implements ConvertContext {
  CourseContext(this.course);
  final Course course;
  final problems = <String>[];
  String where = '';

  @override
  LinkTarget resolveLink(
    String href, {
    required String baseDir,
    required String origin,
  }) {
    if (href.startsWith('lesson:')) {
      final code = href.substring(7);
      final l = course.byCode[code];
      if (l == null) {
        problems.add('$where: link to unknown lesson $code');
        return UrlTarget(href);
      }
      return TopicTarget(l.id);
    }
    if (href.startsWith('module:')) {
      final code = href.substring(7);
      final m = course.modulesByCode[code];
      if (m == null) {
        problems.add('$where: link to unknown module $code');
        return UrlTarget(href);
      }
      return RouteTarget('/learn/module/${m.id}');
    }
    if (href.startsWith('https://') || href.startsWith('http://')) {
      return UrlTarget(href);
    }
    problems.add('$where: unsupported link "$href"');
    return UrlTarget(href);
  }

  @override
  String? resolveImage(
    String src, {
    required String baseDir,
    required String origin,
  }) {
    problems.add('$where: images are not supported ($src); use a diagram');
    return null;
  }

  @override
  void warn(String message) => problems.add('$where: $message');
}

/// Converts course Markdown, including Sysarch's fenced extensions:
/// `check`, `callout-<kind>`, `diagram` and `cards`.
class CourseMarkdown {
  CourseMarkdown(this.ctx)
    : _md = MdToBlocks(ctx, baseDir: '', origin: 'course');
  final CourseContext ctx;
  final MdToBlocks _md;

  /// Cards found while converting (from `cards` fences).
  final cards = <CardContent>[];

  List<Block> blocks(String markdown) => convertNodes(parseMarkdown(markdown));

  /// Inline-only Markdown (options, short labels) as spans.
  List<Span> spans(String markdown) {
    final bs = blocks(markdown);
    if (bs.length != 1 || bs.first is! ParagraphBlock) {
      ctx.problems.add('${ctx.where}: expected one line of text: "$markdown"');
      return [Span(markdown)];
    }
    return (bs.first as ParagraphBlock).spans;
  }

  List<Block> convertNodes(List<md.Node> nodes) {
    final out = <Block>[];
    for (final n in nodes) {
      final fence = _fence(n);
      if (fence == null) {
        out.addAll(_md.convert([n]));
        continue;
      }
      final (lang, body) = fence;
      if (lang == 'check') {
        out.add(_check(body));
      } else if (lang.startsWith('callout-')) {
        out.add(_callout(lang.substring(8), body));
      } else if (lang == 'diagram') {
        out.add(_diagram(body));
      } else if (lang == 'cards') {
        _cards(body);
      } else {
        out.addAll(_md.convert([n]));
      }
    }
    return out;
  }

  static const _custom = {'check', 'diagram', 'cards'};

  (String, String)? _fence(md.Node n) {
    if (n is! md.Element || n.tag != 'pre') return null;
    final code = (n.children ?? const []).whereType<md.Element>().firstOrNull;
    final cls = code?.attributes['class'] ?? '';
    final lang = RegExp(r'language-([\w-]+)').firstMatch(cls)?.group(1);
    if (lang == null) return null;
    if (!_custom.contains(lang) && !lang.startsWith('callout-')) return null;
    return (lang, code!.textContent);
  }

  YamlMap _yamlMap(String body, String what) {
    final y = loadYaml(body);
    if (y is! YamlMap) {
      throw FormatException('${ctx.where}: $what must be a YAML map');
    }
    return y;
  }

  Block _check(String body) {
    final y = _yamlMap(body, 'check');
    final q = y['q'] as String?;
    if (q == null) throw FormatException('${ctx.where}: check without q');
    final options = (y['options'] as YamlList?)?.cast<Object>();
    final explanation = (y['a'] ?? y['why']) as String?;
    if (explanation == null) {
      throw FormatException('${ctx.where}: check "$q" has no a/why');
    }
    if (options != null) {
      final answer = y['answer'];
      if (answer is! int || answer < 0 || answer >= options.length) {
        throw FormatException('${ctx.where}: check "$q" has a bad answer');
      }
      return CheckBlock(
        style: 'choice',
        prompt: blocks(q),
        options: [for (final o in options) spans('$o')],
        answer: answer,
        explanation: blocks(explanation),
      );
    }
    return CheckBlock(
      style: 'recall',
      prompt: blocks(q),
      explanation: blocks(explanation),
    );
  }

  Block _callout(String kind, String body) {
    if (!CalloutBlock.kinds.contains(kind)) {
      throw FormatException('${ctx.where}: unknown callout kind "$kind"');
    }
    String? title;
    var text = body;
    final first = body.split('\n').first;
    if (first.startsWith('title:')) {
      title = first.substring(6).trim();
      text = body.substring(first.length).trimLeft();
    }
    return CalloutBlock(kind: kind, title: title, blocks: blocks(text));
  }

  Block _diagram(String body) {
    final y = _yamlMap(body, 'diagram');
    final alt = y['alt'] as String?;
    if (alt == null || alt.trim().isEmpty) {
      throw FormatException('${ctx.where}: diagram needs alt text');
    }
    final nodes = <Json>[];
    final ids = <String>{};
    for (final n in (y['nodes'] as YamlList).cast<YamlMap>()) {
      final id = '${n['id']}';
      final kind = (n['kind'] as String?) ?? 'service';
      if (!DiagramBlock.nodeKinds.contains(kind)) {
        throw FormatException('${ctx.where}: diagram node kind "$kind"');
      }
      if (!ids.add(id)) {
        throw FormatException('${ctx.where}: duplicate diagram node "$id"');
      }
      nodes.add({
        'id': id,
        'label': '${n['label'] ?? id}',
        'kind': kind,
        'row': n['row'] as int,
        'col': n['col'] as int,
        if (n['note'] != null) 'note': '${n['note']}',
      });
    }
    final edges = <Json>[];
    for (final e in (y['edges'] as YamlList? ?? YamlList()).cast<Object>()) {
      final Json edge;
      if (e is YamlList) {
        edge = {
          'from': '${e[0]}',
          'to': '${e[1]}',
          if (e.length > 2) 'label': '${e[2]}',
        };
      } else {
        final m = e as YamlMap;
        edge = {
          'from': '${m['from']}',
          'to': '${m['to']}',
          if (m['label'] != null) 'label': '${m['label']}',
          if (m['style'] != null) 'style': '${m['style']}',
          if (m['dir'] != null) 'dir': '${m['dir']}',
        };
      }
      for (final end in [edge['from'], edge['to']]) {
        if (!ids.contains(end)) {
          throw FormatException('${ctx.where}: edge to unknown node "$end"');
        }
      }
      edges.add(edge);
    }
    final groups = <Json>[];
    for (final g in (y['groups'] as YamlList? ?? YamlList()).cast<YamlMap>()) {
      final members = [for (final m in g['nodes'] as YamlList) '$m'];
      for (final m in members) {
        if (!ids.contains(m)) {
          throw FormatException('${ctx.where}: group has unknown node "$m"');
        }
      }
      groups.add({'label': '${g['label']}', 'nodes': members});
    }
    return DiagramBlock(
      nodes: nodes,
      edges: edges,
      groups: groups,
      alt: alt.trim(),
      caption: y['caption'] as String?,
    );
  }

  void _cards(String body) {
    final y = loadYaml(body);
    if (y is! YamlList) {
      throw FormatException('${ctx.where}: cards must be a YAML list');
    }
    for (final c in y.cast<YamlMap>()) {
      final q = c['q'] as String?, a = c['a'] as String?;
      if (q == null || a == null) {
        throw FormatException('${ctx.where}: card needs q and a');
      }
      cards.add(CardContent(front: blocks(q), back: blocks(a)));
    }
  }
}

/// Parses one lesson file into sections.
///
/// Text before the first `##` heading is the overview; each `##` starts a
/// section; front-matter `refs` become a "Go deeper" section.
LessonContent parseLesson(CourseLesson lesson, String text, CourseContext ctx) {
  ctx.where = 'lesson ${lesson.code}';
  final (meta, body) = splitFrontMatter(text, ctx.where);
  final summary = (meta['summary'] as String?)?.trim() ?? '';
  if (summary.isEmpty) ctx.problems.add('${ctx.where}: missing summary');
  final prereq = [for (final p in (meta['prereq'] as YamlList?) ?? []) '$p'];
  for (final p in prereq) {
    if (!ctx.course.byCode.containsKey(p)) {
      ctx.problems.add('${ctx.where}: unknown prerequisite $p');
    }
  }
  final refs = [for (final r in (meta['refs'] as YamlList?) ?? []) '$r'];
  final conv = CourseMarkdown(ctx);
  final nodes = parseMarkdown(body);
  final sections = <LessonSection>[];
  final slugger = Slugger();
  var title = lesson.title;
  var level = 0;
  var pending = <md.Node>[];

  void flush() {
    final blocks = conv.convertNodes(pending);
    pending = [];
    if (level == 0 && blocks.isEmpty) return;
    final id = level == 0
        ? '${lesson.id}.overview'
        : '${lesson.id}.${idSlug(slugger.slug(title))}';
    sections.add(
      LessonSection(
        id: id,
        title: title,
        level: level,
        kind: 'lesson',
        blocks: blocks,
      ),
    );
  }

  for (final n in nodes) {
    if (n is md.Element && n.tag == 'h1') {
      ctx.problems.add('${ctx.where}: use ## for sections, not #');
    }
    if (n is md.Element && n.tag == 'h2') {
      flush();
      title = mdText(n).trim();
      level = 1;
      continue;
    }
    pending.add(n);
  }
  flush();

  if (refs.isNotEmpty) {
    sections.add(
      LessonSection(
        id: '${lesson.id}.go-deeper',
        title: 'Go deeper: in the books',
        level: 1,
        kind: 'furtherReading',
        blocks: [
          ListBlock(
            ordered: false,
            start: 1,
            items: [
              for (final r in refs) [ParagraphBlock(conv.spans(r))],
            ],
          ),
        ],
      ),
    );
  }
  return LessonContent(
    summary: summary,
    prereq: prereq,
    refs: refs,
    sections: sections,
    cards: conv.cards,
  );
}
