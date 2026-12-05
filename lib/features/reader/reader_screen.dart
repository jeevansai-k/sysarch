import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

import '../../app/providers.dart';
import '../../data/repositories/progress_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/components/overlays.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/blocks.dart';
import '../../domain/models/content.dart';
import '../../domain/models/note.dart';
import '../common/link_actions.dart';
import '../common/text_utils.dart';
import '../notes/highlights.dart';
import '../notes/note_editor.dart';
import '../notes/notes_screen.dart';
import 'block_views.dart';
import 'course_blocks.dart';
import 'image_viewer.dart';
import 'reading_session.dart';
import 'section_view.dart';

/// Lesson reader (plan.md §11): one lazy scroll per topic, outline jumps,
/// text size, automatic + manual read tracking, figures with zoom.
class ReaderScreen extends ConsumerWidget {
  const ReaderScreen({
    super.key,
    required this.topicId,
    this.initialSectionId,
    this.embedded = false,
  });

  final String topicId;
  final String? initialSectionId;

  /// Shown inside the desktop split view (no back button).
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topic = ref.watch(topicDetailProvider(topicId));
    final images = ref.watch(imagesProvider);
    return switch ((topic, images)) {
      (AsyncData(value: final t?), AsyncData(value: final imgs)) => _Reader(
        key: ValueKey('reader-$topicId'),
        topic: t,
        images: imgs,
        initialSectionId: initialSectionId,
        embedded: embedded,
      ),
      (AsyncData(value: null), _) => _Shell(
        embedded: embedded,
        child: const EmptyState(
          icon: CupertinoIcons.book,
          title: 'Lesson not found',
          message: 'This lesson is not part of the current content.',
        ),
      ),
      (AsyncError(), _) || (_, AsyncError()) => _Shell(
        embedded: embedded,
        child: EmptyState(
          icon: CupertinoIcons.exclamationmark_circle,
          title: 'Could not open this lesson',
          action: AppButton(
            label: 'Try again',
            style: AppButtonStyle.tinted,
            onPressed: () => ref.invalidate(topicDetailProvider(topicId)),
          ),
        ),
      ),
      _ => const _Shell(embedded: false, child: Center(child: AppSpinner())),
    };
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.child, required this.embedded});
  final Widget child;
  final bool embedded;
  @override
  Widget build(BuildContext context) => AppPage(
    title: '',
    largeTitle: false,
    showBack: !embedded && Navigator.of(context).canPop(),
    slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
  );
}

class _Reader extends ConsumerStatefulWidget {
  const _Reader({
    super.key,
    required this.topic,
    required this.images,
    this.initialSectionId,
    required this.embedded,
  });
  final TopicDetail topic;
  final Map<String, ImageMeta> images;
  final String? initialSectionId;
  final bool embedded;

  @override
  ConsumerState<_Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<_Reader> with WidgetsBindingObserver {
  final _scroll = ScrollController();
  final _list = ListController();
  final _rootKey = GlobalKey();
  final _sectionKeys = <String, GlobalKey>{};
  final _endKeys = <String, GlobalKey>{};
  late ReadingSession _session;
  late final ProgressRepository _repo;
  Timer? _timer;
  bool _foreground = true;
  String? _current;
  int _pendingStudySeconds = 0;
  final _selection = SelectionRegistry();

  List<Section> get _sections => widget.topic.sections;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _repo = ref.read(progressRepositoryProvider);
    for (final s in _sections) {
      _sectionKeys[s.id] = GlobalKey(debugLabel: 'section ${s.id}');
      _endKeys[s.id] = GlobalKey(debugLabel: 'end ${s.id}');
    }
    final read = ref.read(readSectionsProvider).value ?? const <String>{};
    _session = ReadingSession(
      words: {
        for (final s in _sections)
          if (s.countsForProgress) s.id: s.words,
      },
      alreadyRead: read,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    unawaited(
      ref
          .read(progressRepositoryProvider)
          .recordVisit(widget.topic.id, widget.initialSectionId),
    );
    if (widget.initialSectionId != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _jumpTo(widget.initialSectionId!, animate: false),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _flushStudyTime();
    _scroll.dispose();
    _list.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) _flushStudyTime();
  }

  void _flushStudyTime() {
    if (_pendingStudySeconds <= 0) return;
    final s = _pendingStudySeconds;
    _pendingStudySeconds = 0;
    unawaited(_repo.addStudySeconds(s));
  }

  /// Once a second: which section is under the reading line, which section
  /// ends are visible, and does any section now count as read?
  void _tick() {
    if (!mounted || !_foreground) return;
    if (!TickerMode.valuesOf(context).enabled) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    final rootBox = _rootKey.currentContext?.findRenderObject() as RenderBox?;
    if (rootBox == null || !rootBox.attached || !rootBox.hasSize) return;
    final origin = rootBox.localToGlobal(Offset.zero);
    final top =
        origin.dy +
        MediaQuery.paddingOf(context).top +
        AppPage.barHeight(context);
    final bottom =
        origin.dy + rootBox.size.height - MediaQuery.paddingOf(context).bottom;
    final line = top + (bottom - top) * 0.35;

    String? current;
    for (final e in _sectionKeys.entries) {
      final box = e.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y <= line && y + box.size.height >= line) {
        current = e.key;
        break;
      }
    }
    final visibleEnds = <String>[];
    for (final e in _endKeys.entries) {
      final box = e.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y >= top - 1 && y <= bottom) visibleEnds.add(e.key);
    }
    final newlyRead = _session.tick(
      current: current,
      visibleEnds: visibleEnds,
      seconds: 1,
    );
    final repo = _repo;
    for (final id in newlyRead) {
      unawaited(repo.markRead(id, manual: false));
    }
    if (current != null && current != _current) {
      _current = current;
      unawaited(repo.recordVisit(widget.topic.id, current));
    }
    _pendingStudySeconds++;
    if (_pendingStudySeconds >= 30) _flushStudyTime();
  }

  Future<void> _toggleRead(Section s, bool isRead) async {
    final repo = _repo;
    if (isRead) {
      _session.setRead(s.id, false);
      await repo.markUnread(s.id);
    } else {
      _session.setRead(s.id, true);
      await repo.markRead(s.id, manual: true);
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _jumpTo(String sectionId, {bool animate = true}) {
    final index = _sections.indexWhere((s) => s.id == sectionId);
    if (index < 0 || !_scroll.hasClients || !_list.isAttached) return;
    // Item 0 is the topic header; sections start at 1.
    final itemIndex = index + 1;
    final barOffset =
        MediaQuery.paddingOf(context).top +
        AppPage.barHeight(context) +
        AppSpace.xs;
    final reduce = context.reduceMotion;
    void settle() {
      if (!_scroll.hasClients) return;
      final target = (_scroll.offset - barOffset).clamp(
        0.0,
        _scroll.position.maxScrollExtent,
      );
      _scroll.jumpTo(target);
    }

    if (!animate || reduce) {
      _list.jumpToItem(
        index: itemIndex,
        scrollController: _scroll,
        alignment: 0,
      );
      settle();
      return;
    }
    _list.animateToItem(
      index: itemIndex,
      scrollController: _scroll,
      alignment: 0,
      duration: (d) =>
          Duration(milliseconds: (220 + d / 12).clamp(220, 520).round()),
      curve: (_) => Curves.easeInOutCubic,
    );
    Future<void>.delayed(const Duration(milliseconds: 560), () {
      if (mounted) settle();
    });
  }

  void _onLink(LinkTarget target) {
    switch (target) {
      case SectionLink(:final sectionId, :final topicId)
          when topicId == widget.topic.id:
        _jumpTo(sectionId);
      case TopicLink(:final topicId) when topicId == widget.topic.id:
        if (_scroll.hasClients) {
          _scroll.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          );
        }
      default:
        handleLink(context, target);
    }
  }

  void _openContents(Set<String> read) {
    showPanel<void>(
      sideSheet: true,
      context,
      title: 'Contents',
      builder: (ctx) {
        final c = ctx.colors;
        final items = _sections
            .where((s) => s.kind != SectionKind.furtherReading)
            .toList();
        return ListView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.md,
            0,
            AppSpace.md,
            AppSpace.lg,
          ),
          itemCount: items.length,
          itemBuilder: (ctx, i) {
            final s = items[i];
            final isRead = read.contains(s.id);
            final title = s.level == 0
                ? 'Overview'
                : displaySectionTitle(s.title);
            return Padding(
              padding: EdgeInsets.only(left: (s.level - 1).clamp(0, 3) * 16.0),
              child: ListRow(
                title: title,
                chevron: false,
                semanticLabel: '$title${isRead ? ', read' : ''}',
                trailing: s.countsForProgress
                    ? Icon(
                        isRead
                            ? CupertinoIcons.checkmark_circle_fill
                            : CupertinoIcons.circle,
                        size: 18,
                        color: isRead ? c.success : c.tertiaryLabel,
                      )
                    : null,
                onTap: () {
                  Navigator.of(ctx).pop();
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _jumpTo(s.id),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  List<String> get _sectionOrder => [for (final s in _sections) s.id];

  /// Saves selected text as a highlight; with [thenEdit] opens the editor
  /// so the learner can write a note about it straight away.
  Future<void> _highlight(
    List<TextAnchor> anchors,
    String? sectionId, {
    bool thenEdit = false,
  }) async {
    if (anchors.isEmpty) {
      showToast(context, 'Select some lesson text first');
      return;
    }
    final note = await ref
        .read(notesRepositoryProvider)
        .addHighlight(
          topicId: widget.topic.id,
          sectionId: sectionId,
          anchors: anchors,
        );
    unawaited(HapticFeedback.selectionClick());
    if (!mounted) return;
    if (thenEdit) {
      await showNoteEditor(context, note: note, focusBody: true);
    } else {
      showToast(context, 'Highlighted', icon: CupertinoIcons.pencil_outline);
    }
  }

  void _highlightSelection({bool thenEdit = false}) {
    final sel = _selection.collect(_sectionOrder);
    unawaited(_highlight(sel.anchors, sel.sectionId, thenEdit: thenEdit));
  }

  /// Selected-text menu: Highlight and Add Note first (the phone toolbar
  /// pages its items), then the system items such as Copy.
  Widget _selectionMenu(BuildContext context, SelectableRegionState state) {
    final sel = _selection.collect(_sectionOrder);
    final items = <ContextMenuButtonItem>[];
    if (sel.anchors.isNotEmpty) {
      void run(bool edit) {
        ContextMenuController.removeAny();
        state.clearSelection();
        unawaited(_highlight(sel.anchors, sel.sectionId, thenEdit: edit));
      }

      items.addAll([
        ContextMenuButtonItem(label: 'Highlight', onPressed: () => run(false)),
        ContextMenuButtonItem(label: 'Add Note', onPressed: () => run(true)),
      ]);
    }
    items.addAll(state.contextMenuButtonItems);
    return CupertinoAdaptiveTextSelectionToolbar.buttonItems(
      anchors: state.contextMenuAnchors,
      buttonItems: items,
    );
  }

  void _openNote(String noteId) {
    final notes = ref.read(topicNotesProvider(widget.topic.id)).value;
    final note = notes?.where((n) => n.id == noteId).firstOrNull;
    if (note == null) return;
    showNoteEditor(context, note: note);
  }

  void _openLessonNotes() {
    showPanel<void>(
      context,
      sideSheet: true,
      title: 'Notes',
      builder: (ctx) => LessonNotesPanel(
        topicId: widget.topic.id,
        onOpen: (n) {
          Navigator.of(ctx).pop();
          if (n.sectionId != null) _jumpTo(n.sectionId!);
          showNoteEditor(context, note: n);
        },
        onNew: () async {
          Navigator.of(ctx).pop();
          final note = await ref
              .read(notesRepositoryProvider)
              .addNote(topicId: widget.topic.id, sectionId: _current);
          if (!mounted) return;
          await showNoteEditor(context, note: note, focusBody: true);
        },
      ),
    );
  }

  /// Copies a lesson figure into Notes.
  Future<void> _saveFigure(
    FigureBlock figure,
    ImageMeta image,
    String heroTag,
  ) async {
    final section = _sections
        .where((s) => heroTag.startsWith('fig/${s.id}/'))
        .firstOrNull;
    final data = await rootBundle.load(image.assetPath);
    await ref
        .read(notesRepositoryProvider)
        .addFigure(
          topicId: widget.topic.id,
          sectionId: section?.id,
          bytes: data.buffer.asUint8List(),
          extension: image.file.split('.').last,
          caption: figure.caption ?? figure.alt,
          aspect: image.aspectRatio,
        );
    unawaited(HapticFeedback.selectionClick());
  }

  /// Saves a rendered diagram (PNG) into Notes.
  Future<void> _saveDiagram(
    Uint8List png,
    double aspect,
    String caption,
  ) async {
    await ref
        .read(notesRepositoryProvider)
        .addFigure(
          topicId: widget.topic.id,
          sectionId: _current,
          bytes: png,
          extension: 'png',
          caption: caption,
          aspect: aspect,
        );
  }

  void _openTextSize() {
    showPanel<void>(
      context,
      title: 'Text size',
      builder: (_) => const _TextSizePanel(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final read = ref.watch(readSectionsProvider).value ?? const <String>{};
    final course = ref.watch(courseProvider).value;
    final t = widget.topic;
    final lessonNotes = ref.watch(topicNotesProvider(t.id)).value ?? const [];
    final next = course?.lessonAfter(t.id);
    final module = t.module;
    final lastInModule =
        module != null &&
        module.lessonIds.isNotEmpty &&
        module.lessonIds.last == t.id;
    final c = context.colors;
    final text = context.text;
    final pad = contentPadding(context, maxWidth: text.readingMeasure);
    final progressIds = [
      for (final s in _sections)
        if (s.countsForProgress) s.id,
    ];
    final readCount = progressIds.where(read.contains).length;

    final header = Padding(
      padding: const EdgeInsets.only(top: 2, bottom: AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (module == null
                    ? t.track.title
                    : 'Lesson ${t.summary.code} · ${module.title}')
                .toUpperCase(),
            style: text.footnote.copyWith(
              color: c.secondaryLabel,
              fontWeight: FontWeight.w600,
            ),
          ),
          Semantics(header: true, child: Text(t.title, style: text.title1)),
          const SizedBox(height: 6),
          Text(
            '${t.summary.estMinutes} min · $readCount of ${plural(progressIds.length, 'section')} read',
            style: text.subheadline.copyWith(color: c.secondaryLabel),
          ),
          if (t.prereq.isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 2,
              children: [
                Text(
                  'Before you start:',
                  style: text.footnote.copyWith(color: c.secondaryLabel),
                ),
                for (final p in t.prereq)
                  AppButton(
                    label: '${p.code} ${p.title}',
                    style: AppButtonStyle.plain,
                    onPressed: () => goToTopic(context, p.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    final footer = Padding(
      padding: const EdgeInsets.only(top: AppSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lastInModule && (module.hasQuiz || module.hasExercise))
            InsetSection(
              header: 'Finish module ${module.code}',
              children: [
                if (module.hasQuiz)
                  ListRow(
                    title: 'Module quiz',
                    subtitle: plural(module.quizSize, 'question'),
                    onTap: () =>
                        context.push('/learn/module/${module.id}/quiz'),
                  ),
                if (module.hasExercise)
                  ListRow(
                    title: 'Design exercise',
                    subtitle: 'Put the module into practice',
                    onTap: () =>
                        context.push('/learn/module/${module.id}/exercise'),
                  ),
              ],
            ),
          if (next != null)
            InsetSection(
              header: 'Up next',
              children: [
                ListRow(
                  title: '${next.code}  ${next.title}',
                  subtitle: next.available
                      ? '${next.estMinutes} min'
                      : 'In preparation',
                  onTap: next.available
                      ? () => goToTopic(context, next.id)
                      : () => goToModule(context, next.moduleId),
                ),
              ],
            ),
          if (module != null)
            Center(
              child: AppButton(
                label: 'Back to module ${module.code}',
                icon: CupertinoIcons.square_list,
                style: AppButtonStyle.plain,
                onPressed: () => goToModule(context, module.id),
              ),
            ),
        ],
      ),
    );

    return DiagramActions(
      onSave: _saveDiagram,
      child: LinkScope(
        onLink: _onLink,
        onImage: (fig, meta, tag) => openImageViewer(
          context,
          fig,
          meta,
          tag,
          onAddToNotes: () => _saveFigure(fig, meta, tag),
        ),
        child: HighlightScope(
          byBlock: highlightsByBlock(lessonNotes),
          registry: _selection,
          onTapHighlight: _openNote,
          child: ImageScope(
            images: widget.images,
            child: KeyedSubtree(
              key: _rootKey,
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(
                    LogicalKeyboardKey.equal,
                    meta: true,
                  ): () =>
                      _scale(0.05),
                  const SingleActivator(
                    LogicalKeyboardKey.equal,
                    control: true,
                  ): () =>
                      _scale(0.05),
                  const SingleActivator(
                    LogicalKeyboardKey.minus,
                    meta: true,
                  ): () =>
                      _scale(-0.05),
                  const SingleActivator(
                    LogicalKeyboardKey.minus,
                    control: true,
                  ): () =>
                      _scale(-0.05),
                  const SingleActivator(
                    LogicalKeyboardKey.keyH,
                    meta: true,
                    shift: true,
                  ): _highlightSelection,
                  const SingleActivator(
                    LogicalKeyboardKey.keyH,
                    control: true,
                    shift: true,
                  ): _highlightSelection,
                },
                child: AppPage(
                  title: t.title,
                  largeTitle: false,
                  fadeInTitle: true,
                  controller: _scroll,
                  showBack: widget.embedded ? false : null,
                  maxContentWidth: text.readingMeasure,
                  actions: [
                    _BookmarkButton(topicId: widget.topic.id),
                    AppIconButton(
                      icon: CupertinoIcons.list_bullet,
                      label: 'Contents',
                      onPressed: () => _openContents(read),
                    ),
                    AppIconButton(
                      icon: CupertinoIcons.pencil_outline,
                      label: 'Notes',
                      onPressed: _openLessonNotes,
                    ),
                    AppIconButton(
                      icon: CupertinoIcons.textformat_size,
                      label: 'Text size',
                      onPressed: _openTextSize,
                    ),
                  ],
                  slivers: [
                    SliverPadding(
                      padding: pad,
                      sliver: SuperSliverList.builder(
                        listController: _list,
                        itemCount: _sections.length + 2,
                        itemBuilder: (context, i) {
                          if (i == 0) return header;
                          if (i == _sections.length + 1) return footer;
                          final s = _sections[i - 1];
                          final isRead = read.contains(s.id);
                          return KeyedSubtree(
                            key: _sectionKeys[s.id],
                            child: SectionView(
                              section: s,
                              isRead: isRead,
                              endKey: _endKeys[s.id]!,
                              onToggleRead: () => _toggleRead(s, isRead),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  selectable: true,
                  contextMenuBuilder: _selectionMenu,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _scale(double delta) {
    ref
        .read(settingsProvider.notifier)
        .update(
          (s) => s.copyWith(
            readingScale: (s.readingScale + delta).clamp(0.85, 1.4),
          ),
        );
  }
}

class _TextSizePanel extends ConsumerWidget {
  const _TextSizePanel();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        AppSpace.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Load balancers distribute incoming client requests to computing resources such as application servers and databases.',
            style: context.text.reading,
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Text(
                'A',
                style: context.text.footnote.copyWith(color: c.secondaryLabel),
              ),
              Expanded(
                child: CupertinoSlider(
                  value: s.readingScale,
                  min: 0.85,
                  max: 1.4,
                  divisions: 11,
                  activeColor: c.tint,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .update((x) => x.copyWith(readingScale: v)),
                ),
              ),
              Text(
                'A',
                style: context.text.title2.copyWith(color: c.secondaryLabel),
              ),
            ],
          ),
          Text(
            '${(s.readingScale * 100).round()}% · also follows your system text size',
            textAlign: TextAlign.center,
            style: context.text.footnote.copyWith(color: c.secondaryLabel),
          ),
        ],
      ),
    );
  }
}

/// Saves or unsaves the lesson, with a short confirmation.
class _BookmarkButton extends ConsumerWidget {
  const _BookmarkButton({required this.topicId});
  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(lessonSavedProvider(topicId)).value ?? false;
    return AppIconButton(
      icon: saved ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
      label: saved ? 'Remove from saved' : 'Save lesson',
      onPressed: () async {
        final now = await ref
            .read(bookmarksRepositoryProvider)
            .toggle('topic', topicId);
        if (!context.mounted) return;
        unawaited(HapticFeedback.selectionClick());
        showToast(
          context,
          now ? 'Saved' : 'Removed from saved',
          icon: now ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
        );
      },
    );
  }
}
