import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/services/course_progress.dart';

class _Chapter {
  _Chapter(this.n, this.title, this.page, this.lessons, this.exercises);
  final int n;
  final String title;
  final int? page;
  final List<String> lessons;
  final List<String> exercises;
}

class _Book {
  _Book(this.title, this.chapters);
  final String title;
  final List<_Chapter> chapters;
}

final _coverageProvider = FutureProvider<List<_Book>>((ref) async {
  final text = await rootBundle.loadString('assets/content/coverage.json');
  final j = jsonDecode(text) as Map<String, Object?>;
  return [
    for (final b in (j['books'] as List).cast<Map>())
      _Book(b['title'] as String, [
        for (final c in (b['chapters'] as List).cast<Map>())
          _Chapter(
            c['n'] as int,
            c['title'] as String,
            c['page'] as int?,
            (c['lessons'] as List).cast<String>(),
            (c['exercises'] as List).cast<String>(),
          ),
      ]),
  ];
});

/// How much of each source book the learner has studied: per chapter, the
/// share of the lessons (and exercises) that teach it which are finished.
class CoverageScreen extends ConsumerWidget {
  const CoverageScreen({super.key});

  static double _chapterValue(_Chapter ch, CourseOverview o) {
    final total = ch.lessons.length + ch.exercises.length;
    if (total == 0) return 0;
    final done =
        ch.lessons.where(o.lessonDone).length +
        ch.exercises.where((e) => o.exerciseStatus[e] == 'completed').length;
    return done / total;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(_coverageProvider).value;
    final course = ref.watch(courseProvider).value;
    final c = context.colors;
    final t = context.text;
    final pad = contentPadding(context, maxWidth: 720);
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpace.sm),
        child: Text(
          'Every section of these four books is taught by a lesson or design '
          'exercise in the course. Read the books alongside for depth.',
          style: t.subheadline.copyWith(color: c.secondaryLabel),
        ),
      ),
    ];
    if (books == null || course == null) {
      children.add(const Center(child: AppSpinner()));
    } else {
      for (final b in books) {
        final values = [for (final ch in b.chapters) _chapterValue(ch, course)];
        final overall = values.isEmpty
            ? 0.0
            : values.reduce((a, x) => a + x) / values.length;
        children.add(
          InsetSection(
            header: '${b.title} · ${(overall * 100).floor()}%',
            separatorInset: 16,
            children: [
              for (final (i, ch) in b.chapters.indexed)
                ListRow(
                  title: 'Ch. ${ch.n}  ${ch.title}',
                  subtitle: [
                    if (ch.page != null) 'p. ${ch.page}',
                    '${ch.lessons.length} lesson${ch.lessons.length == 1 ? '' : 's'}',
                    if (ch.exercises.isNotEmpty) 'exercise',
                  ].join(' · '),
                  chevron: false,
                  semanticLabel:
                      'Chapter ${ch.n}, ${ch.title}, '
                      '${(values[i] * 100).floor()} percent studied',
                  trailing: values[i] >= 1
                      ? Icon(
                          CupertinoIcons.checkmark_circle_fill,
                          size: 22,
                          color: c.success,
                        )
                      : ProgressRing(value: values[i], size: 22, stroke: 3),
                ),
            ],
          ),
        );
      }
    }
    children.add(const SizedBox(height: AppSpace.xxl));
    return AppPage(
      title: 'Book coverage',
      maxContentWidth: 720,
      slivers: [
        SliverPadding(
          padding: pad,
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}
