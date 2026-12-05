import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design/components/controls.dart';
import '../../design/components/overlays.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../../domain/models/note.dart';
import '../../domain/services/notes_markdown.dart';
import '../common/link_actions.dart';
import 'note_editor.dart';
import 'note_widgets.dart';
import 'notes_export.dart';

enum NotesFilter { all, highlights, notes, figures }

/// Everything the learner has saved, grouped by lesson in course order.
/// Recall mode hides each note until tapped, so reviewing notes becomes
/// active recall instead of re-reading.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _search = TextEditingController();
  NotesFilter _filter = NotesFilter.all;
  bool _recall = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      final q = _search.text.trim().toLowerCase();
      if (q != _query) setState(() => _query = q);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Note n, String topicTitle) {
    final kindOk = switch (_filter) {
      NotesFilter.all => true,
      NotesFilter.highlights => n.kind == NoteKind.highlight,
      NotesFilter.notes => n.kind == NoteKind.note,
      NotesFilter.figures => n.hasImage,
    };
    if (!kindOk) return false;
    if (_query.isEmpty) return true;
    return [
      n.quote,
      n.body,
      n.imageCaption,
      topicTitle,
    ].any((s) => s != null && s.toLowerCase().contains(_query));
  }

  Future<void> _newNote() async {
    final note = await ref.read(notesRepositoryProvider).addNote();
    if (!mounted) return;
    await showNoteEditor(context, note: note, focusBody: true);
  }

  Future<void> _delete(Note n) async {
    final repo = ref.read(notesRepositoryProvider);
    final row = await repo.removeForUndo(n.id);
    if (row == null || !mounted) return;
    showToast(
      context,
      'Note deleted',
      icon: CupertinoIcons.trash,
      actionLabel: 'Undo',
      onAction: () => repo.restore(row),
    );
  }

  Future<void> _export(List<Note> notes, List<TopicSummary> topics) async {
    final md = notesToMarkdown(
      notes,
      lessonTitles: {for (final x in topics) x.id: '${x.code}  ${x.title}'},
      lessonOrder: {for (var i = 0; i < topics.length; i++) topics[i].id: i},
      exportedAt: ref.read(clockProvider).now(),
    );
    try {
      final done = await ref.read(notesExporterProvider).export(md);
      if (done != null && mounted) {
        showToast(context, done, icon: CupertinoIcons.checkmark_alt);
      }
    } on Object catch (e) {
      if (mounted) {
        showToast(
          context,
          'Could not export notes',
          icon: CupertinoIcons.exclamationmark_circle,
        );
      }
      debugPrint('Notes export failed: $e');
    }
  }

  void _open(Note n) {
    showNoteEditor(
      context,
      note: n,
      onShowInLesson: n.topicId == null
          ? null
          : () => goToTopic(context, n.topicId!, sectionId: n.sectionId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final notesAsync = ref.watch(notesProvider);
    final topics = ref.watch(topicsProvider).value ?? const <TopicSummary>[];
    final titles = {for (final x in topics) x.id: x.title};
    final order = {for (var i = 0; i < topics.length; i++) topics[i].id: i};
    final all = notesAsync.value ?? const <Note>[];

    // Group by lesson in course order; notes without a lesson go last.
    final groups = <String?, List<Note>>{};
    for (final n in all) {
      final title = titles[n.topicId] ?? 'General';
      if (!_matches(n, title)) continue;
      (groups[n.topicId] ??= []).add(n);
    }
    final keys = groups.keys.toList()
      ..sort((a, b) => (order[a] ?? 1 << 20).compareTo(order[b] ?? 1 << 20));

    final items = <Widget>[];
    for (final k in keys) {
      final title = titles[k] ?? 'General';
      items.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(4, AppSpace.lg, 4, AppSpace.xs),
          child: Semantics(
            header: true,
            child: Text(title, style: t.headline.copyWith(color: c.label)),
          ),
        ),
      );
      for (final n in groups[k]!) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: Semantics(
              customSemanticsActions: {
                const CustomSemanticsAction(label: 'Delete note'): () =>
                    _delete(n),
              },
              child: Dismissible(
                key: ValueKey('swipe-${n.id}'),
                direction: DismissDirection.endToStart,
                background: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: c.danger,
                    shape: AppRadii.shape(AppRadii.card),
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpace.lg),
                      child: Icon(CupertinoIcons.trash, color: c.onTint),
                    ),
                  ),
                ),
                onDismissed: (_) => _delete(n),
                child: NoteCard(
                  key: ValueKey(n.id),
                  note: n,
                  recall: _recall,
                  contextLabel: noteKindLabel(n.kind),
                  onOpen: () => _open(n),
                ),
              ),
            ),
          ),
        );
      }
    }

    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppSpace.touch(context.isDesktop),
          child: CupertinoSearchTextField(
            controller: _search,
            placeholder: 'Search notes',
            style: t.body.copyWith(color: c.label),
            borderRadius: BorderRadius.circular(AppRadii.cell),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        AppSegmented<NotesFilter>(
          label: 'Show',
          values: const {
            NotesFilter.all: 'All',
            NotesFilter.highlights: 'Highlights',
            NotesFilter.notes: 'Notes',
            NotesFilter.figures: 'Figures',
          },
          selected: _filter,
          onChanged: (v) => setState(() => _filter = v),
        ),
        if (_recall) ...[
          const SizedBox(height: AppSpace.sm),
          Text(
            'Recall mode: try to remember each note from its lesson name, then tap it to check.',
            style: t.footnote.copyWith(color: c.secondaryLabel),
          ),
        ],
      ],
    );

    Widget body;
    if (notesAsync.isLoading && all.isEmpty) {
      body = const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: AppSpinner()),
      );
    } else if (all.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: CupertinoIcons.pencil_outline,
          title: 'No notes yet',
          message:
              'In a lesson, select text and choose Highlight or Add Note. '
              'Open a figure to save it here too.',
          action: AppButton(
            label: 'New note',
            icon: CupertinoIcons.square_pencil,
            style: AppButtonStyle.tinted,
            onPressed: _newNote,
          ),
        ),
      );
    } else if (items.isEmpty) {
      body = SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpace.xl),
          child: EmptyState(
            icon: CupertinoIcons.search,
            title: 'No matching notes',
            message: _query.isEmpty ? null : 'Nothing matches “$_query”.',
          ),
        ),
      );
    } else {
      body = SliverList.list(children: items);
    }

    return AppPage(
      title: 'Notes',
      maxContentWidth: 720,
      actions: [
        if (all.isNotEmpty)
          AppIconButton(
            icon: CupertinoIcons.square_arrow_up,
            label: 'Export notes',
            onPressed: () => _export(all, topics),
          ),
        if (all.isNotEmpty)
          AppIconButton(
            icon: _recall ? CupertinoIcons.eye_slash_fill : CupertinoIcons.eye,
            label: _recall ? 'Turn off recall mode' : 'Recall mode',
            onPressed: () => setState(() => _recall = !_recall),
          ),
        AppIconButton(
          icon: CupertinoIcons.square_pencil,
          label: 'New note',
          onPressed: _newNote,
        ),
      ],
      slivers: [
        SliverPadding(
          padding: contentPadding(context, maxWidth: 720),
          sliver: SliverMainAxisGroup(
            slivers: [
              if (all.isNotEmpty) SliverToBoxAdapter(child: controls),
              body,
              const SliverToBoxAdapter(child: SizedBox(height: AppSpace.xl)),
            ],
          ),
        ),
      ],
    );
  }
}

/// The notes of one lesson, opened from the reader's toolbar.
class LessonNotesPanel extends ConsumerWidget {
  const LessonNotesPanel({
    super.key,
    required this.topicId,
    required this.onOpen,
    required this.onNew,
  });
  final String topicId;
  final void Function(Note note) onOpen;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(topicNotesProvider(topicId)).value;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        0,
        AppSpace.md,
        AppSpace.lg,
      ),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            label: 'New note',
            icon: CupertinoIcons.square_pencil,
            style: AppButtonStyle.tinted,
            onPressed: onNew,
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        if (notes == null)
          const Center(child: AppSpinner())
        else if (notes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
            child: Text(
              'Select text in this lesson and choose Highlight or Add Note.',
              style: context.text.subheadline.copyWith(
                color: context.colors.secondaryLabel,
              ),
            ),
          )
        else
          for (final n in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm),
              child: NoteCard(
                key: ValueKey(n.id),
                note: n,
                onOpen: () => onOpen(n),
              ),
            ),
      ],
    );
  }
}
