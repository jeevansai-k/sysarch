import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/repositories/bookmarks_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';

/// Lessons the learner saved from the reader, newest first.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final saved = ref.watch(bookmarksProvider).value ?? const <Bookmark>[];
    final course = ref.watch(courseProvider).value;
    final lessons = [
      for (final b in saved)
        if (b.targetType == BookmarksRepository.lesson &&
            course?.lessonById[b.targetId] != null)
          course!.lessonById[b.targetId]!,
    ];

    return AppPage(
      title: 'Saved lessons',
      largeTitle: false,
      slivers: [
        if (course == null)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: AppSpinner()),
          )
        else if (lessons.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: CupertinoIcons.bookmark,
              title: 'No saved lessons',
              message:
                  'Tap the bookmark button in a lesson to keep it here for '
                  'quick access.',
            ),
          )
        else
          SliverToBoxAdapter(
            child: InsetSection(
              separatorInset: 58,
              children: [
                for (final l in lessons)
                  ListRow(
                    title: '${l.code}  ${l.title}',
                    subtitle:
                        '${course.moduleById[l.moduleId]?.title ?? ''} · '
                        '${l.estMinutes} min',
                    leading: TintedIcon(
                      icon: CupertinoIcons.bookmark_fill,
                      color: c.tint,
                    ),
                    onTap: () => context.go('/learn/topic/${l.id}'),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
