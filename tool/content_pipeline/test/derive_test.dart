import 'package:content_pipeline/content_pipeline.dart';
import 'package:test/test.dart';

Section _s(
  String id,
  String title,
  String text, {
  String? parent,
  int level = 1,
}) => Section(
  id: 't.$id',
  topicId: 't',
  title: title,
  level: level,
  kind: SectionKind.lesson,
  anchor: id,
  parentId: parent,
  blocks: [
    ParagraphBlock([Span(text)]),
  ],
);

Topic _topic() {
  final t = Topic(
    id: 't',
    trackId: 'k',
    title: 'Cache',
    anchor: 't',
    core: true,
    order: 0,
  );
  t.sections.addAll([
    _s(
      'overview',
      'Overview',
      'Caching improves page load times and reduces load on servers.',
      level: 0,
    ),
    _s(
      'cache-aside',
      'Cache-aside',
      'The application is responsible for reading and writing from storage directly.',
    ),
    _s(
      'write-through',
      'Write-through',
      'The application uses the cache as the main data store, reading and writing data to it.',
    ),
    _s(
      'write-behind',
      'Write-behind',
      'The application adds or updates an entry in the cache and later writes it asynchronously.',
    ),
  ]);
  return t;
}

void main() {
  test('redact hides the term, hyphen/space-insensitive and plural', () {
    expect(
      redact('Message queues receive messages', 'Message queues'),
      '____ receive messages',
    );
    expect(redact('a write through cache', 'Write-through'), 'a ____ cache');
    expect(redact('Load balancers help', 'Load balancer'), '____ help');
  });

  test('formatNs', () {
    expect(formatNs(0.5), '0.5 ns');
    expect(formatNs(150000), '150 µs');
    expect(formatNs(150000000), '150 ms');
  });

  test('explain cards come from first paragraphs and point to sources', () {
    final cards = Deriver([_topic()], excludeTopics: {}).cards();
    expect(cards.map((c) => c.id), contains('derived-explain-t.cache-aside'));
    final overview = cards.firstWhere((c) => c.sectionId == 't.overview');
    expect(overview.frontText, 'Explain: Cache');
  });

  test('term questions are valid and never reveal the answer', () {
    final qs = Deriver([_topic()], excludeTopics: {}).termQuestions();
    expect(qs, hasLength(3));
    for (final q in qs) {
      expect(q.options.toSet(), hasLength(q.options.length));
      expect(q.answer, inInclusiveRange(0, q.options.length - 1));
      final prompt = q.prompt.map((b) => b.text).join(' ');
      expect(
        prompt.toLowerCase(),
        isNot(contains(q.options[q.answer].toLowerCase())),
      );
    }
  });

  test('derivation is deterministic', () {
    final a = Deriver([
      _topic(),
    ], excludeTopics: {}).termQuestions().map((q) => q.toJson()).toList();
    final b = Deriver([
      _topic(),
    ], excludeTopics: {}).termQuestions().map((q) => q.toJson()).toList();
    expect(a.toString(), b.toString());
  });

  test('excluded topics produce nothing', () {
    expect(Deriver([_topic()], excludeTopics: {'t'}).cards(), isEmpty);
  });
}
