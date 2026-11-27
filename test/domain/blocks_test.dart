import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/domain/models/blocks.dart';

void main() {
  test('parses every block type and skips unknown ones', () {
    final blocks = ContentBlock.listFromJson([
      {
        'type': 'heading',
        'level': 3,
        'spans': [
          {'text': 'Title'},
        ],
      },
      {
        'type': 'paragraph',
        'spans': [
          {'text': 'See '},
          {
            'text': 'cache',
            'link': {'kind': 'section', 'id': 'cache.overview'},
          },
          {'text': ' and ', 'strong': true},
          {
            'text': 'docs',
            'link': {'kind': 'url', 'url': 'https://example.com'},
          },
        ],
      },
      {
        'type': 'list',
        'ordered': true,
        'start': 3,
        'items': [
          [
            {
              'type': 'paragraph',
              'spans': [
                {'text': 'x'},
              ],
            },
          ],
        ],
      },
      {
        'type': 'code',
        'lang': 'python',
        'code': 'x = 1',
        'tokens': [
          {'text': 'x', 'kind': 'variable'},
          {'text': ' = 1'},
        ],
      },
      {
        'type': 'table',
        'align': ['left'],
        'header': [
          [
            {'text': 'A'},
          ],
        ],
        'rows': [
          [
            [
              {'text': '1'},
            ],
          ],
        ],
      },
      {
        'type': 'figure',
        'image': 'abc',
        'alt': 'Diagram',
        'source': {'title': 'S', 'url': 'http://s'},
      },
      {
        'type': 'quote',
        'blocks': [
          {'type': 'rule'},
        ],
      },
      {'type': 'video', 'src': 'x'},
    ]);
    expect(blocks.map((b) => b.runtimeType.toString()), [
      'HeadingBlock',
      'ParagraphBlock',
      'ListBlock',
      'CodeBlock',
      'TableBlock',
      'FigureBlock',
      'QuoteBlock',
    ]);
    final p = blocks[1] as ParagraphBlock;
    expect(p.plainText, 'See cache and docs');
    final link = p.runs[1].link as SectionLink;
    expect(link.topicId, 'cache');
    expect(p.runs[3].link, isA<UrlLink>());
    expect((blocks[2] as ListBlock).start, 3);
    expect((blocks[3] as CodeBlock).tokens, hasLength(2));
    expect((blocks[4] as TableBlock).columnCount, 1);
    expect((blocks[5] as FigureBlock).sourceTitle, 'S');
  });

  test('missing fields fall back safely', () {
    final b = ContentBlock.fromJson({'type': 'figure'}) as FigureBlock;
    expect(b.imageId, isNull);
    expect(b.alt, 'Diagram');
    expect(LinkTarget.fromJson({'kind': 'nope'}), isNull);
    expect(ContentBlock.listFromJson(null), isEmpty);
  });
}
