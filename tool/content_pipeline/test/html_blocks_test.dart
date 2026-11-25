import 'package:content_pipeline/content_pipeline.dart';
import 'package:test/test.dart';

import 'fake_context.dart';

void main() {
  late FakeContext ctx;
  late HtmlToBlocks conv;
  setUp(() {
    ctx = FakeContext();
    conv = HtmlToBlocks(ctx, baseDir: '', origin: 'test');
  });

  test('README figure block → figure with source credit', () {
    final blocks = conv.convert('''
<p align="center">
  <img src="images/h81n9iK.png">
  <br/>
  <i><a href=http://example.com/patterns>Source: Scalable system design patterns</a></i>
</p>''');
    expect(blocks, hasLength(1));
    final f = blocks.single as FigureBlock;
    expect(f.imageId, 'images/h81n9iK.png');
    expect(f.sourceTitle, 'Scalable system design patterns');
    expect(f.sourceUrl, 'http://example.com/patterns');
    expect(f.caption, isNull);
  });

  test('GitHub-styled Anki HTML loses styles but keeps structure', () {
    final blocks = conv.convert(
      '<h2 style="margin-top: 24px"><a class="anchor" href="#x"><svg></svg></a>Load balancer</h2>'
      '<p style="color: rgb(36, 41, 46)">Distributes <strong>requests</strong> '
      'to <a href="#servers">servers</a>.</p>'
      '<ul style="padding-left: 2em"><li>One</li><li>Two <code>x</code></li></ul>',
    );
    expect(blocks.map((b) => b.type), ['heading', 'paragraph', 'list']);
    expect(blocks[0].text, 'Load balancer');
    final p = blocks[1] as ParagraphBlock;
    expect(p.text, 'Distributes requests to servers.');
    expect(p.spans.firstWhere((s) => s.text == 'requests').strong, isTrue);
    expect(
      p.spans.firstWhere((s) => s.text == 'servers').link,
      isA<SectionTarget>(),
    );
    final list = blocks[2] as ListBlock;
    expect(list.items, hasLength(2));
    expect(ctx.links, ['#servers']); // the GitHub anchor icon is dropped
  });

  test('highlighted code keeps language and gets tokens', () {
    final blocks = conv.convert(
      '<div class="highlight highlight-source-python"><pre>def f(x):\n    return x</pre></div>',
    );
    final code = blocks.single as CodeBlock;
    expect(code.lang, 'python');
    expect(code.code, 'def f(x):\n    return x');
    expect(
      code.tokens!.any((t) => t.kind == 'keyword' && t.text == 'def'),
      isTrue,
    );
    expect(code.tokens!.map((t) => t.text).join(), code.code);
  });

  test('tables keep header, rows and alignment', () {
    final t =
        conv
                .convert(
                  '<table><tr><th align="right">A</th><th>B</th></tr><tr><td>1</td><td>2</td></tr></table>',
                )
                .single
            as TableBlock;
    expect(t.header.map(plainText), ['A', 'B']);
    expect(t.rows.single.map(plainText), ['1', '2']);
    expect(t.align, ['right', 'left']);
  });

  test('unavailable image keeps the figure with a null image', () {
    final f =
        conv.convert('<p><img src="http://x/missing.png"></p>').single
            as FigureBlock;
    expect(f.imageId, isNull);
  });

  test(':+1: becomes a check mark', () {
    expect(conv.convert('<p>Read it :+1:</p>').single.text, 'Read it ✓');
  });
}
