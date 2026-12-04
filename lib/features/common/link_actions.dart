import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../design/components/overlays.dart';
import '../../domain/models/blocks.dart';

/// Navigates to a topic (optionally a section) in the Learn tab.
void goToTopic(BuildContext context, String topicId, {String? sectionId}) {
  final q = sectionId == null
      ? ''
      : '?section=${Uri.encodeQueryComponent(sectionId)}';
  context.go('/learn/topic/${Uri.encodeComponent(topicId)}$q');
}

/// Opens a course module (its lessons, quiz and exercise).
void goToModule(BuildContext context, String moduleId) {
  context.go('/learn/module/${Uri.encodeComponent(moduleId)}');
}

/// Opens an external URL in the system browser; copies it if that fails.
Future<void> openExternal(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null &&
      (uri.scheme == 'http' ||
          uri.scheme == 'https' ||
          uri.scheme == 'mailto')) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
  }
  if (!ok && context.mounted) {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      showToast(
        context,
        "Couldn't open the link — copied it instead",
        icon: CupertinoIcons.link,
      );
    }
  }
}

/// Default handling for links inside content.
void handleLink(BuildContext context, LinkTarget target) {
  switch (target) {
    case UrlLink(:final url):
      openExternal(context, url);
    case SectionLink(:final sectionId, :final topicId):
      goToTopic(context, topicId, sectionId: sectionId);
    case TopicLink(:final topicId):
      goToTopic(context, topicId);
    case RouteLink(:final path) when path.startsWith('/learn'):
      context.go(path);
    case ExerciseLink() || RouteLink():
      showToast(
        context,
        'Practice and review arrive in the next update',
        icon: CupertinoIcons.sparkles,
      );
  }
}
