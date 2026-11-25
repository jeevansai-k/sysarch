import 'package:content_pipeline/content_pipeline.dart';
import 'package:test/test.dart';

import 'fake_context.dart';

List<Block> md(String src, [FakeContext? ctx]) => MdToBlocks(
  ctx ?? FakeContext(),
  baseDir: '',
  origin: 'test',
).convert(parseMarkdown(src));

void main() {
  test('paragraph spans: bold, code, links; whitespace collapsed', () {
    final p =
        md('Use  **caches** and `redis`, see [cache](#cache).').single
            as ParagraphBlock;
    expect(p.text, 'Use caches and redis, see cache.');
    expect(p.spans.firstWhere((s) => s.text == 'caches').strong, isTrue);
    expect(p.spans.firstWhere((s) => s.text == 'redis').code, isTrue);
    expect(
      p.spans.firstWhere((s) => s.text == 'cache').link,
      isA<SectionTarget>(),
    );
  });

  test(
    'image-only paragraph becomes a figure; "Imgur" alt is not a caption',
    () {
      final f = md('![Imgur](images/OfVllex.png)').single as FigureBlock;
      expect(f.imageId, 'images/OfVllex.png');
      expect(f.caption, isNull);
    },
  );

  test('GFM table with emoji shortcode', () {
    final t = md('| A | B |\n|---|:---:|\n| x | :+1: |').single as TableBlock;
    expect(t.rows.single.map(plainText), ['x', '✓']);
    expect(t.align, ['left', 'center']);
  });

  test('fenced code keeps language and tokens', () {
    final c = md('```python\nx = 1\n```').single as CodeBlock;
    expect(c.lang, 'python');
    expect(c.code, 'x = 1');
    expect(c.tokens, isNotNull);
  });

  test('loose and tight lists', () {
    final l = md('* one\n* two\n    * nested').single as ListBlock;
    expect(l.items, hasLength(2));
    expect(l.items[1].whereType<ListBlock>(), isNotEmpty);
  });

  test('raw HTML block is delegated to the HTML converter', () {
    final b = md(
      '<p align="center">\n  <img src="images/a.png">\n  <br/>\n  <i><a href=http://s>Source: S</a></i>\n</p>',
    );
    expect((b.single as FigureBlock).sourceTitle, 'S');
  });

  test('heading shift', () {
    final conv = MdToBlocks(FakeContext(), baseDir: '', origin: 't');
    final h =
        conv.convert(parseMarkdown('### Use cases'), headingShift: -1).single
            as HeadingBlock;
    expect(h.level, 2);
  });
}
