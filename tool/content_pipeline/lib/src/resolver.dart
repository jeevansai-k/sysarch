import 'package:path/path.dart' as p;

import 'blocks.dart';
import 'config.dart';
import 'convert_context.dart';
import 'images.dart';

/// Link + image resolution for every document (plan.md §6.1).
class ContentResolver implements ConvertContext {
  ContentResolver({
    required this.config,
    required this.images,
    required this.anchorIndex,
    required this.exerciseDirs,
    required this.warnings,
  });

  final PipelineConfig config;
  final ImageRegistry images;

  /// README anchor → in-app target.
  final Map<String, LinkTarget> anchorIndex;

  /// Repo-relative exercise directory → exercise ID.
  final Map<String, String> exerciseDirs;
  final List<String> warnings;

  /// README anchors that could not be resolved: anchor → origins.
  final unresolved = <String, Set<String>>{};

  static const _repoPath = '/donnemartin/system-design-primer';

  @override
  void warn(String message) => warnings.add(message);

  @override
  String? resolveImage(
    String src, {
    required String baseDir,
    required String origin,
  }) => images.resolve(src, baseDir: baseDir, origin: origin);

  @override
  LinkTarget resolveLink(
    String href, {
    required String baseDir,
    required String origin,
  }) {
    final h = href.trim();
    if (h.startsWith('#')) {
      final exercise = _exerciseFor(baseDir);
      if (exercise != null) return ExerciseTarget(exercise);
      return _anchor(h.substring(1), origin);
    }
    final uri = Uri.tryParse(h);
    if (uri == null) return UrlTarget(h);
    if (uri.hasScheme) {
      if ((uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.host == 'github.com' &&
          uri.path.toLowerCase().startsWith(_repoPath)) {
        var rest = uri.path.substring(_repoPath.length);
        rest = rest.replaceFirst(RegExp(r'^/(blob|tree)/[^/]+'), '');
        rest = rest.replaceFirst(RegExp(r'^/'), '');
        return _repoPathTarget(
          Uri.decodeComponent(rest),
          uri.fragment,
          origin,
          h,
        );
      }
      return UrlTarget(h);
    }
    final rel = p.posix.normalize(
      p.posix.join(baseDir, Uri.decodeComponent(uri.path)),
    );
    return _repoPathTarget(rel, uri.fragment, origin, h);
  }

  LinkTarget _repoPathTarget(
    String rel,
    String fragment,
    String origin,
    String original,
  ) {
    final path = rel.replaceFirst(RegExp(r'/$'), '');
    if (path.isEmpty || path == '.' || path == 'README.md') {
      return fragment.isEmpty
          ? const RouteTarget('/learn')
          : _anchor(fragment, origin);
    }
    final exercise = _exerciseFor(path);
    if (exercise != null) return ExerciseTarget(exercise);
    if (path.startsWith('..')) return UrlTarget(original);
    final frag = fragment.isEmpty ? '' : '#$fragment';
    return UrlTarget('${config.lock.blobUrl(path)}$frag');
  }

  String? _exerciseFor(String path) {
    for (final e in exerciseDirs.entries) {
      if (path == e.key || path.startsWith('${e.key}/')) return e.value;
    }
    return null;
  }

  LinkTarget _anchor(String raw, String origin) {
    final anchor = Uri.decodeComponent(
      raw,
    ).replaceFirst('user-content-', '').toLowerCase();
    final hit = anchorIndex[anchor];
    if (hit != null) return hit;
    final redirect = config.topicMap.anchorRedirects[anchor];
    if (redirect != null) return parseRedirect(redirect);
    unresolved.putIfAbsent(anchor, () => <String>{}).add(origin);
    return UrlTarget('${config.lock.readmeUrl}#$anchor');
  }

  static LinkTarget parseRedirect(String r) {
    final i = r.indexOf(':');
    final kind = r.substring(0, i);
    final value = r.substring(i + 1);
    return switch (kind) {
      'route' => RouteTarget(value),
      'exercise' => ExerciseTarget(value),
      'topic' => TopicTarget(value),
      'section' => SectionTarget(value),
      _ => UrlTarget(value),
    };
  }
}
