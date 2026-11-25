import 'package:content_pipeline/content_pipeline.dart';
import 'package:test/test.dart';

import 'fake_context.dart';

const _readme = '''
# Title

## Cache

Caching improves page load times and can reduce the load on servers and databases.

### Client caching

Caches can be located on the client side.

### Disadvantage(s): cache

* Complexity

#### Source(s) and further reading

* [Link](http://example.com)

## Other

Not mapped.
''';

TopicMapConfig _cfg() => TopicMapConfig(
  tracks: [
    TrackConfig(
      id: 'data',
      title: 'Data',
      icon: 'database',
      tint: 'teal',
      core: true,
      topics: [TopicConfig(anchor: 'cache')],
    ),
  ],
  ignoredHeadings: {'title', 'other'},
  anchorRedirects: {},
);

void main() {
  test('plans topics and sections with kinds, levels and parents', () {
    final doc = ReadmeDoc.parse(_readme);
    final errors = <String>[];
    final (tracks, plans) = planReadme(doc, _cfg(), errors.add);
    expect(errors, isEmpty);
    expect(tracks.single.topicIds, ['cache']);
    final s = plans.single.sections;
    expect(s.map((x) => x.id), [
      'cache.overview',
      'cache.client-caching',
      'cache.disadvantages-cache',
      'cache.sources-and-further-reading',
    ]);
    expect(s.map((x) => x.kind), [
      SectionKind.lesson,
      SectionKind.lesson,
      SectionKind.tradeoffs,
      SectionKind.furtherReading,
    ]);
    expect(s[3].parentId, 'cache.disadvantages-cache');
    expect(s[3].level, 2);
  });

  test('converts sections and derives a summary', () {
    final doc = ReadmeDoc.parse(_readme);
    final (_, plans) = planReadme(doc, _cfg(), (_) {});
    convertTopic(
      doc,
      plans.single,
      MdToBlocks(FakeContext(), baseDir: '', origin: 't'),
    );
    final t = plans.single.topic;
    expect(
      t.summary,
      'Caching improves page load times and can reduce the load on servers and databases.',
    );
    expect(t.sections.first.blocks.single, isA<ParagraphBlock>());
  });

  test('unknown topic anchor is an error', () {
    final cfg = TopicMapConfig(
      tracks: [
        TrackConfig(
          id: 'x',
          title: 'X',
          icon: 'i',
          tint: 't',
          core: true,
          topics: [TopicConfig(anchor: 'nope')],
        ),
      ],
      ignoredHeadings: {},
      anchorRedirects: {},
    );
    final errors = <String>[];
    planReadme(ReadmeDoc.parse(_readme), cfg, errors.add);
    expect(errors.single, contains('nope'));
  });

  test('firstSentence skips abbreviations', () {
    expect(
      firstSentence('Use a CDN, e.g. Cloudflare. Then more.'),
      'Use a CDN, e.g. Cloudflare.',
    );
  });
}
