import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';

import 'blocks.dart';
import 'model.dart';
import 'readme.dart' show firstSentence;
import 'slug.dart';

/// Derived study material (decision D1): generated only from the repo's own
/// structure and text. Nothing here invents facts; every item points back to
/// its source section and is listed in the content report for review.
class Deriver {
  Deriver(this.topics, {required this.excludeTopics});

  final List<Topic> topics;

  /// Topics that never produce derived items (e.g. the interview framework).
  final Set<String> excludeTopics;

  static final _skipTitle = RegExp(
    r'^(step\b|when\b|how\b|why\b|what\b|next\b|source|disadvantage|additional\b)',
    caseSensitive: false,
  );

  Iterable<Topic> get _coreTopics =>
      topics.where((t) => t.core && !excludeTopics.contains(t.id));

  /// The defining text of a section: its first paragraph (+ the list it
  /// introduces when the paragraph ends with a colon).
  static List<Block>? definitionOf(Section s) {
    if (s.blocks.isEmpty) return null;
    final first = s.blocks.first;
    if (first is! ParagraphBlock) return null;
    if (wordCount(first.text) < 8) return null;
    if (first.text.trimRight().endsWith(':') &&
        s.blocks.length > 1 &&
        s.blocks[1] is ListBlock) {
      return [first, s.blocks[1]];
    }
    return [first];
  }

  static String termOf(Topic t, Section s) => s.level == 0 ? t.title : s.title;

  bool _usableTerm(String term) =>
      !_skipTitle.hasMatch(term) && !term.contains(':') && term.length <= 60;

  /// "Explain: X" cards and "Disadvantages of X" cards.
  List<Card> cards() {
    final out = <Card>[];
    var order = 0;
    for (final t in _coreTopics) {
      for (final s in t.sections) {
        if (s.kind == SectionKind.lesson) {
          final term = termOf(t, s);
          final def = definitionOf(s);
          if (def == null || !_usableTerm(term)) continue;
          out.add(
            Card(
              id: 'derived-explain-${s.id}',
              deck: 'derived',
              origin: CardOrigin.derived,
              derivedKind: 'explain',
              front: [
                ParagraphBlock([
                  const Span('Explain: '),
                  Span(term, strong: true),
                ]),
              ],
              back: def,
              order: order++,
              topicId: t.id,
              sectionId: s.id,
            ),
          );
        } else if (s.kind == SectionKind.tradeoffs &&
            s.blocks.any((b) => b is ListBlock)) {
          final colon = s.title.indexOf(':');
          var subject = colon >= 0 ? s.title.substring(colon + 1).trim() : '';
          if (subject.isEmpty) {
            final parent = t.sections
                .where((x) => x.id == s.parentId)
                .firstOrNull;
            subject = parent == null ? t.title : termOf(t, parent);
          }
          out.add(
            Card(
              id: 'derived-tradeoffs-${s.id}',
              deck: 'derived',
              origin: CardOrigin.derived,
              derivedKind: 'tradeoffs',
              front: [
                ParagraphBlock([
                  const Span('What are the disadvantages of '),
                  Span(subject, strong: true),
                  const Span('?'),
                ]),
              ],
              back: s.blocks,
              order: order++,
              topicId: t.id,
              sectionId: s.id,
            ),
          );
        }
      }
    }
    return out;
  }

  /// Term-matching multiple choice, from groups of sibling sections.
  List<QuizQuestion> termQuestions() {
    final out = <QuizQuestion>[];
    for (final t in _coreTopics) {
      final groups = <String?, List<Section>>{};
      for (final s in t.sections) {
        if (s.kind != SectionKind.lesson || s.level == 0) continue;
        if (definitionOf(s) == null || !_usableTerm(s.title)) continue;
        groups.putIfAbsent(s.parentId, () => []).add(s);
      }
      for (final group in groups.values) {
        if (group.length < 3) continue;
        for (final s in group) {
          final def = (definitionOf(s)!.first as ParagraphBlock).text;
          final redacted = redact(def, s.title);
          final others =
              [
                for (final o in group)
                  if (o != s) o.title,
              ]..sort(
                (a, b) => stableHash(
                  '${s.id}|$a',
                ).compareTo(stableHash('${s.id}|$b')),
              );
          final distractors = <String>[];
          for (final o in others) {
            if (distractors.length == 3) break;
            if (_mentions(redacted, o)) continue; // would give the answer away
            distractors.add(o);
          }
          if (distractors.length < 2) continue;
          if (_mentions(redacted, s.title)) continue;
          final options = [s.title, ...distractors]
            ..sort(
              (a, b) =>
                  stableHash('${s.id}#$a').compareTo(stableHash('${s.id}#$b')),
            );
          out.add(
            QuizQuestion(
              id: 'quiz-term-${s.id}',
              topicId: t.id,
              kind: 'term',
              prompt: [
                const ParagraphBlock([
                  Span('Which term matches this description?'),
                ]),
                QuoteBlock([
                  ParagraphBlock([Span(redacted)]),
                ]),
              ],
              options: options,
              answer: options.indexOf(s.title),
              sourceSectionId: s.id,
            ),
          );
        }
      }
    }
    return out;
  }

  /// Numeric questions from the latency and powers-of-two tables.
  List<QuizQuestion> numericQuestions() {
    final out = <QuizQuestion>[];
    final latency = topics.where((t) => t.id == 'latency-numbers').firstOrNull;
    if (latency != null) out.addAll(_latency(latency));
    final powers = topics.where((t) => t.id == 'powers-of-two').firstOrNull;
    if (powers != null) out.addAll(_powers(powers));
    return out;
  }

  Iterable<QuizQuestion> _latency(Topic t) sync* {
    final section = t.sections.firstWhere(
      (s) => s.blocks.any((b) => b is CodeBlock),
      orElse: () => t.sections.first,
    );
    final code = section.blocks.whereType<CodeBlock>().firstOrNull?.code ?? '';
    final rows = <(String, double)>[];
    for (final line in const LineSplitter().convert(code)) {
      final m = RegExp(r'^(.+?)\s{2,}([\d,.]+)\s+ns\b').firstMatch(line);
      if (m == null) continue;
      rows.add((
        m.group(1)!.trim(),
        double.parse(m.group(2)!.replaceAll(',', '')),
      ));
    }
    final values = {for (final r in rows) formatNs(r.$2): r.$2};
    for (final (op, ns) in rows) {
      final correct = formatNs(ns);
      final candidates =
          values.entries
              .where(
                (e) =>
                    e.key != correct &&
                    (math.log(e.value) - math.log(ns)).abs() / math.ln10 >= 0.5,
              )
              .map((e) => e.key)
              .toList()
            ..sort(
              (a, b) => stableHash('$op|$a').compareTo(stableHash('$op|$b')),
            );
      if (candidates.length < 3) continue;
      final options = [correct, ...candidates.take(3)]
        ..sort((a, b) => stableHash('$op#$a').compareTo(stableHash('$op#$b')));
      yield QuizQuestion(
        id: 'quiz-latency-${idSlug(op)}',
        topicId: t.id,
        kind: 'numeric',
        prompt: [
          ParagraphBlock([
            const Span('Roughly how long does this take? '),
            Span(op, strong: true),
          ]),
        ],
        options: options,
        answer: options.indexOf(correct),
        sourceSectionId: section.id,
      );
    }
  }

  Iterable<QuizQuestion> _powers(Topic t) sync* {
    final section = t.sections.firstWhere(
      (s) => s.blocks.any((b) => b is CodeBlock),
      orElse: () => t.sections.first,
    );
    final code = section.blocks.whereType<CodeBlock>().firstOrNull?.code ?? '';
    final bytes = <int, String>{};
    final approx = <int, String>{};
    for (final line in const LineSplitter().convert(code)) {
      final m = RegExp(r'^(\d+)\s+[\d,]+(.*)$').firstMatch(line);
      if (m == null) continue;
      final power = int.parse(m.group(1)!);
      final rest = m.group(2)!;
      final b = RegExp(r'(\d+ [KMGTP]B)').firstMatch(rest)?.group(1);
      final a = RegExp(
        r'(\d+ (?:thousand|million|billion|trillion))',
      ).firstMatch(rest)?.group(1);
      if (b != null) bytes[power] = b;
      if (a != null) approx[power] = a;
    }
    Iterable<QuizQuestion> make(
      Map<int, String> table,
      String kind,
      String Function(int) question,
    ) sync* {
      for (final e in table.entries) {
        final others = table.values.where((v) => v != e.value).toList()
          ..sort(
            (a, b) => stableHash(
              '$kind${e.key}|$a',
            ).compareTo(stableHash('$kind${e.key}|$b')),
          );
        if (others.length < 2) continue;
        final options = [e.value, ...others.take(3)]
          ..sort(
            (a, b) => stableHash(
              '$kind${e.key}#$a',
            ).compareTo(stableHash('$kind${e.key}#$b')),
          );
        yield QuizQuestion(
          id: 'quiz-pow2-$kind-${e.key}',
          topicId: t.id,
          kind: 'numeric',
          prompt: [
            ParagraphBlock([Span(question(e.key))]),
          ],
          options: options,
          answer: options.indexOf(e.value),
          sourceSectionId: section.id,
        );
      }
    }

    yield* make(bytes, 'bytes', (n) => '2^$n bytes is about how much?');
    yield* make(approx, 'approx', (n) => '2^$n is approximately…');
  }

  /// Glossary: term = section title, definition = first sentence.
  List<GlossaryEntry> glossary() {
    final out = <GlossaryEntry>[];
    final seen = <String>{};
    for (final t in _coreTopics) {
      for (final s in t.sections) {
        if (s.kind != SectionKind.lesson) continue;
        final term = termOf(t, s);
        final def = definitionOf(s);
        if (def == null || !_usableTerm(term)) continue;
        final id = idSlug(term);
        if (!seen.add(id)) continue;
        out.add(
          GlossaryEntry(
            id: id,
            term: term,
            definition: firstSentence(def.first.text),
            sectionId: s.id,
          ),
        );
      }
    }
    out.sort((a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()));
    return out;
  }
}

/// Replaces the term (hyphen/space-insensitive, optional plural) with ____.
String redact(String text, String term) {
  final parts = term
      .split(RegExp(r'[\s-]+'))
      .where((w) => w.isNotEmpty)
      .map(RegExp.escape)
      .join(r'[\s-]+');
  if (parts.isEmpty) return text;
  final re = RegExp('\\b$parts(?:e?s)?\\b', caseSensitive: false);
  return text.replaceAll(re, '____');
}

bool _mentions(String text, String term) => redact(text, term) != text;

/// Deterministic ordering key.
int stableHash(String s) => int.parse(
  sha256.convert(utf8.encode(s)).toString().substring(0, 12),
  radix: 16,
);

String formatNs(double ns) {
  String trim(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  if (ns < 1000) return '${trim(ns)} ns';
  if (ns < 1e6) return '${trim(ns / 1000)} µs';
  return '${trim(ns / 1e6)} ms';
}
