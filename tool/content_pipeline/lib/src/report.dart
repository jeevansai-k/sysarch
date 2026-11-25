import 'blocks.dart';
import 'config.dart';
import 'images.dart';
import 'model.dart';

/// Human review report (plan.md §6.1 step 10).
String buildReport({
  required Map<String, int> counts,
  required List<String> errors,
  required List<String> warnings,
  required List<Topic> topics,
  required List<Card> cards,
  required Map<String, List<QuizQuestion>> quizzes,
  required List<Exercise> exercises,
  required List<GlossaryEntry> glossary,
  required ImageRegistry images,
  required LockConfig lock,
  required String cwebp,
  required String contentVersion,
}) {
  final b = StringBuffer();
  String one(String s, [int max = 140]) {
    final t = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.length > max ? '${t.substring(0, max - 1)}…' : t;
  }

  String cell(String s) => one(s).replaceAll('|', r'\|');

  b
    ..writeln('# Sysarch content report')
    ..writeln()
    ..writeln('- Upstream: `${lock.commit}` (${lock.commitDate})')
    ..writeln('- Content version: `$contentVersion`')
    ..writeln('- cwebp: $cwebp')
    ..writeln(
      '- Result: ${errors.isEmpty ? '**OK**' : '**${errors.length} error(s)**'} · ${warnings.length} warning(s)',
    )
    ..writeln()
    ..writeln('## Counts')
    ..writeln()
    ..writeln('| Item | Count |')
    ..writeln('|---|---|');
  for (final e in counts.entries) {
    b.writeln('| ${e.key} | ${e.value} |');
  }

  if (errors.isNotEmpty) {
    b
      ..writeln()
      ..writeln('## Errors')
      ..writeln();
    for (final e in errors) {
      b.writeln('- $e');
    }
  }
  if (warnings.isNotEmpty) {
    b
      ..writeln()
      ..writeln('## Warnings')
      ..writeln();
    for (final w in warnings.toSet()) {
      b.writeln('- $w');
    }
  }

  b
    ..writeln()
    ..writeln('## Topics')
    ..writeln()
    ..writeln(
      '| Track | Topic | Sections | Words | Min | Anki cards | Derived cards | Quiz Qs |',
    )
    ..writeln('|---|---|---|---|---|---|---|---|');
  for (final t in topics) {
    final anki = cards
        .where((c) => c.topicId == t.id && c.origin == CardOrigin.anki)
        .length;
    final derived = cards
        .where((c) => c.topicId == t.id && c.origin == CardOrigin.derived)
        .length;
    b.writeln(
      '| ${t.trackId} | ${t.title} (`${t.id}`) | ${t.sections.length} | ${t.words} | ${t.estMinutes} | $anki | $derived | ${quizzes[t.id]?.length ?? 0} |',
    );
  }

  b
    ..writeln()
    ..writeln('## Exercises')
    ..writeln()
    ..writeln('| Exercise | Kind | Steps | Related topics | Cover |')
    ..writeln('|---|---|---|---|---|');
  for (final e in exercises) {
    b.writeln(
      '| ${e.title} (`${e.id}`) | ${e.kind} | ${e.steps.map((s) => s.id).join(', ')} | ${(e.relatedTopics.toList()..sort()).join(', ')} | ${e.coverImage ?? '—'} |',
    );
  }

  b
    ..writeln()
    ..writeln('## Anki cards (mapping)')
    ..writeln()
    ..writeln('| Deck | Front | Linked to |')
    ..writeln('|---|---|---|');
  for (final c in cards.where((c) => c.origin == CardOrigin.anki)) {
    b.writeln(
      '| ${c.deck} | ${cell(c.frontText)} | ${c.sectionId ?? c.topicId ?? c.exerciseId ?? '**unmapped**'} |',
    );
  }

  b
    ..writeln()
    ..writeln('## Derived cards (review these — decision D1)')
    ..writeln()
    ..writeln('| Kind | Front | Answer (start) | Source |')
    ..writeln('|---|---|---|---|');
  for (final c in cards.where((c) => c.origin == CardOrigin.derived)) {
    b.writeln(
      '| ${c.derivedKind} | ${cell(c.frontText)} | ${cell(c.backText)} | ${c.sectionId} |',
    );
  }

  b
    ..writeln()
    ..writeln('## Derived quiz questions (review these — decision D1)')
    ..writeln();
  for (final e in quizzes.entries) {
    b
      ..writeln('### ${e.key}')
      ..writeln();
    for (final q in e.value) {
      final prompt = one(q.prompt.map((x) => x.text).join(' '), 300);
      final opts = [
        for (var i = 0; i < q.options.length; i++)
          i == q.answer ? '**${q.options[i]}** ✓' : q.options[i],
      ];
      b.writeln('- $prompt → ${opts.join(' · ')}');
    }
    b.writeln();
  }

  b
    ..writeln('## Glossary (${glossary.length})')
    ..writeln();
  for (final g in glossary) {
    b.writeln('- **${g.term}** — ${one(g.definition, 200)}');
  }

  b
    ..writeln()
    ..writeln('## Images')
    ..writeln()
    ..writeln('| ID | Source | Size | Encoding | Bytes |')
    ..writeln('|---|---|---|---|---|');
  var total = 0;
  for (final a in images.assets) {
    total += a.bytes;
    b.writeln(
      '| ${a.id} | ${a.sourcePath} | ${a.width}×${a.height} | ${a.encoding} | ${a.bytes} |',
    );
  }
  b
    ..writeln()
    ..writeln('Total WebP: ${(total / 1024 / 1024).toStringAsFixed(2)} MB')
    ..writeln()
    ..writeln('### Not available offline (caption only — decision D3)')
    ..writeln();
  for (final (origin, src) in images.missing) {
    b.writeln('- `$src` in $origin');
  }
  b
    ..writeln()
    ..writeln('### Alt text')
    ..writeln()
    ..writeln(
      'All figures use generated fallback alt text ("Diagram: ⟨section⟩", decision D2).',
    )
    ..writeln();

  final thirdParty = <String>{};
  for (final t in topics) {
    for (final blk in walkBlocks(t.sections.expand((s) => s.blocks))) {
      if (blk is FigureBlock && blk.sourceTitle != null) {
        thirdParty.add('${blk.sourceTitle} — ${blk.sourceUrl ?? ''}');
      }
    }
  }
  b
    ..writeln('### Figure source credits (licensing check, plan.md §15)')
    ..writeln();
  for (final s in thirdParty.toList()..sort()) {
    b.writeln('- $s');
  }
  return b.toString();
}
