import 'blocks.dart';

/// What converters need from the pipeline: link and image resolution plus a
/// place to report problems. [baseDir] is the repo-relative directory of the
/// document being converted ('' for the README).
abstract interface class ConvertContext {
  /// Resolves [href] found in a document under [baseDir].
  LinkTarget resolveLink(
    String href, {
    required String baseDir,
    required String origin,
  });

  /// Resolves an image `src` to an image ID, or null when it is not available
  /// offline.
  String? resolveImage(
    String src, {
    required String baseDir,
    required String origin,
  });

  void warn(String message);
}
