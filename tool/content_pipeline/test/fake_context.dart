import 'package:content_pipeline/content_pipeline.dart';
import 'package:content_pipeline/src/convert_context.dart';

/// Records lookups; resolves `#anchor` to sections and images to their src.
class FakeContext implements ConvertContext {
  final warnings = <String>[];
  final links = <String>[];

  @override
  LinkTarget resolveLink(
    String href, {
    required String baseDir,
    required String origin,
  }) {
    links.add(href);
    if (href.startsWith('#')) return SectionTarget('t.${href.substring(1)}');
    return UrlTarget(href);
  }

  @override
  String? resolveImage(
    String src, {
    required String baseDir,
    required String origin,
  }) => src.contains('missing') ? null : src;

  @override
  void warn(String message) => warnings.add(message);
}
