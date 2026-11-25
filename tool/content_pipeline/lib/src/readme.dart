import 'package:markdown/markdown.dart' as md;

import 'blocks.dart';
import 'config.dart';
import 'markdown_blocks.dart';
import 'model.dart';
import 'slug.dart';

class HeadingInfo {
  HeadingInfo({
    required this.nodeIndex,
    required this.level,
    required this.text,
    required this.anchor,
  });
  final int nodeIndex;
  final int level;
  final String text;
  final String anchor;
}

/// The README as top-level Markdown nodes plus every heading with its
/// GitHub anchor (de-duplicated in document order, exactly like GitHub).
class ReadmeDoc {
  ReadmeDoc._(this.nodes, this.headings);

  factory ReadmeDoc.parse(String source) {
    final nodes = parseMarkdown(source);
    final slugger = Slugger();
    final headings = <HeadingInfo>[];
    for (var i = 0; i < nodes.length; i++) {
      final n = nodes[i];
      if (n is md.Element && RegExp(r'^h[1-6]$').hasMatch(n.tag)) {
        final text = mdText(n).trim();
        headings.add(
          HeadingInfo(
            nodeIndex: i,
            level: int.parse(n.tag.substring(1)),
            text: text,
            anchor: slugger.slug(text),
          ),
        );
      }
    }
    return ReadmeDoc._(nodes, headings);
  }

  final List<md.Node> nodes;
  final List<HeadingInfo> headings;

  HeadingInfo? byAnchor(String anchor) =>
      headings.where((h) => h.anchor == anchor).firstOrNull;
}

/// A section before its blocks are converted.
class SectionPlan {
  SectionPlan({
    required this.id,
    required this.topicId,
    required this.title,
    required this.level,
    required this.kind,
    required this.anchor,
    required this.parentId,
    required this.start,
    required this.end,
  });
  final String id;
  final String topicId;
  final String title;
  final int level;
  final SectionKind kind;
  final String? anchor;
  final String? parentId;
  final int start; // node index (inclusive)
  final int end; // node index (exclusive)
}

class TopicPlan {
  TopicPlan(this.topic, this.sections);
  final Topic topic;
  final List<SectionPlan> sections;
}

SectionKind kindForTitle(String title) {
  final t = title.toLowerCase();
  if (t.startsWith('source(s) and further reading') ||
      t.startsWith('sources and further reading')) {
    return SectionKind.furtherReading;
  }
  if (t.startsWith('disadvantage(s)') || t.startsWith('disadvantages')) {
    return SectionKind.tradeoffs;
  }
  return SectionKind.lesson;
}

/// Splits the README into tracks/topics/sections using [cfg] (no conversion).
(List<Track>, List<TopicPlan>) planReadme(
  ReadmeDoc doc,
  TopicMapConfig cfg,
  void Function(String) error,
) {
  final tracks = <Track>[];
  final plans = <TopicPlan>[];
  var topicOrder = 0;
  for (var ti = 0; ti < cfg.tracks.length; ti++) {
    final tc = cfg.tracks[ti];
    final track = Track(
      id: tc.id,
      title: tc.title,
      icon: tc.icon,
      tint: tc.tint,
      core: tc.core,
      order: ti,
    );
    tracks.add(track);
    for (final tp in tc.topics) {
      final hIndex = doc.headings.indexWhere((h) => h.anchor == tp.anchor);
      if (hIndex < 0) {
        error('topic_map: README has no heading with anchor "${tp.anchor}"');
        continue;
      }
      final h = doc.headings[hIndex];
      final topicId = tp.id ?? idSlug(tp.anchor);
      final topic = Topic(
        id: topicId,
        trackId: track.id,
        title: tp.title ?? h.text,
        anchor: h.anchor,
        core: track.core,
        order: topicOrder++,
      );
      track.topicIds.add(topicId);

      // Topic range and its sub-headings.
      var endHeading = hIndex + 1;
      while (endHeading < doc.headings.length &&
          doc.headings[endHeading].level > h.level) {
        endHeading++;
      }
      final endNode = endHeading < doc.headings.length
          ? doc.headings[endHeading].nodeIndex
          : doc.nodes.length;
      final subs = doc.headings.sublist(hIndex + 1, endHeading);

      final sections = <SectionPlan>[];
      final usedIds = <String, int>{};
      String uniqueId(String base) {
        final n = usedIds[base];
        usedIds[base] = (n ?? 1) + 1;
        return n == null ? '$topicId.$base' : '$topicId.$base-${n + 1}';
      }

      final overviewEnd = subs.isEmpty ? endNode : subs.first.nodeIndex;
      if (_hasContent(doc.nodes, h.nodeIndex + 1, overviewEnd)) {
        sections.add(
          SectionPlan(
            id: uniqueId('overview'),
            topicId: topicId,
            title: 'Overview',
            level: 0,
            kind: SectionKind.lesson,
            anchor: null,
            parentId: null,
            start: h.nodeIndex + 1,
            end: overviewEnd,
          ),
        );
      }
      final stack = <SectionPlan>[];
      for (var i = 0; i < subs.length; i++) {
        final s = subs[i];
        final rel = s.level - h.level;
        while (stack.isNotEmpty && stack.last.level >= rel) {
          stack.removeLast();
        }
        final plan = SectionPlan(
          id: uniqueId(idSlug(s.text)),
          topicId: topicId,
          title: s.text,
          level: rel,
          kind: kindForTitle(s.text),
          anchor: s.anchor,
          parentId: stack.isEmpty ? null : stack.last.id,
          start: s.nodeIndex + 1,
          end: i + 1 < subs.length ? subs[i + 1].nodeIndex : endNode,
        );
        sections.add(plan);
        stack.add(plan);
      }
      plans.add(TopicPlan(topic, sections));
    }
  }
  return (tracks, plans);
}

bool _hasContent(List<md.Node> nodes, int start, int end) {
  for (var i = start; i < end; i++) {
    if (nodes[i].textContent.trim().isNotEmpty) return true;
    if (nodes[i] is md.Element) return true;
  }
  return false;
}

/// Converts planned sections into real sections with blocks.
void convertTopic(ReadmeDoc doc, TopicPlan plan, MdToBlocks converter) {
  for (final sp in plan.sections) {
    final blocks = converter.convert(doc.nodes.sublist(sp.start, sp.end));
    final section = Section(
      id: sp.id,
      topicId: sp.topicId,
      title: sp.title,
      level: sp.level,
      kind: sp.kind,
      anchor: sp.anchor,
      parentId: sp.parentId,
      blocks: blocks,
    );
    plan.topic.sections.add(section);
  }
  plan.topic.summary = firstSentence(
    plan.topic.sections
            .expand((s) => s.blocks)
            .whereType<ParagraphBlock>()
            .firstOrNull
            ?.text ??
        '',
  );
}

/// First sentence of [text] (abbreviation-aware enough for this content).
String firstSentence(String text, {int maxLength = 280}) {
  final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  final m = RegExp(r'^(.+?[.!?])(?=\s+[A-Z(]|$)').firstMatch(t);
  var s = m?.group(1) ?? t;
  // Do not stop after common abbreviations.
  if (RegExp(r'\b(e\.g|i\.e|etc|vs)\.$').hasMatch(s) && s.length < t.length) {
    final rest = firstSentence(
      t.substring(s.length).trim(),
      maxLength: maxLength,
    );
    s = '$s $rest';
  }
  if (s.length > maxLength) s = '${s.substring(0, maxLength - 1).trimRight()}…';
  return s;
}
