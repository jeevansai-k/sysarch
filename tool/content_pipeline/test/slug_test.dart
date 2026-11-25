import 'package:content_pipeline/content_pipeline.dart';
import 'package:test/test.dart';

void main() {
  test('githubSlug matches GitHub anchors used upstream', () {
    expect(
      githubSlug('Reverse proxy (web server)'),
      'reverse-proxy-web-server',
    );
    expect(
      githubSlug('Design Pastebin.com (or Bit.ly)'),
      'design-pastebincom-or-bitly',
    );
    expect(
      githubSlug('Disadvantage(s): load balancer'),
      'disadvantages-load-balancer',
    );
    expect(
      githubSlug("Design Amazon's sales ranking by category feature"),
      'design-amazons-sales-ranking-by-category-feature',
    );
    expect(
      githubSlug('99.9% availability - three 9s'),
      '999-availability---three-9s',
    );
  });

  test('Slugger de-duplicates in document order', () {
    final s = Slugger();
    expect(
      s.slug('Source(s) and further reading'),
      'sources-and-further-reading',
    );
    expect(
      s.slug('Source(s) and further reading'),
      'sources-and-further-reading-1',
    );
    expect(
      s.slug('Source(s) and further reading'),
      'sources-and-further-reading-2',
    );
  });

  test('idSlug collapses dashes', () {
    expect(
      idSlug('99.9% availability - three 9s'),
      '999-availability-three-9s',
    );
    expect(idSlug('***'), 'untitled');
  });
}
