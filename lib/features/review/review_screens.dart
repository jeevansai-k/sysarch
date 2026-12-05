import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/repositories/review_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/components/overlays.dart';
import '../../design/components/pressable.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/services/sm2.dart';
import '../common/reminder_prompt.dart';
import '../common/text_utils.dart';
import '../reader/block_views.dart';
import 'review_card.dart';

/// Review tab: what is due, the 14-day forecast and per-module decks.
class ReviewHubScreen extends ConsumerWidget {
  const ReviewHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(reviewSummaryProvider).value;
    final course = ref.watch(courseProvider).value;
    final settings = ref.watch(settingsProvider);
    final c = context.colors;
    final t = context.text;
    final pad = contentPadding(context, maxWidth: 720);
    final children = <Widget>[];
    if (summary == null) {
      children.add(const Center(child: AppSpinner()));
    } else {
      final total = summary.total;
      children.addAll([
        DecoratedBox(
          decoration: ShapeDecoration(
            color: c.surface,
            shape: AppRadii.shape(AppRadii.card),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _Stat(label: 'Due', value: summary.due),
                    _Stat(label: 'New', value: summary.newAvailable),
                    _Stat(label: 'Done today', value: summary.reviewedToday),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  'Next 14 days',
                  style: t.footnote.copyWith(
                    color: c.secondaryLabel,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                ForecastBars(summary: summary),
                const SizedBox(height: AppSpace.md),
                AppButton(
                  label: total == 0
                      ? 'All caught up'
                      : 'Review ${plural(total, 'card')}',
                  icon: CupertinoIcons.play_fill,
                  expand: true,
                  onPressed: total == 0
                      ? null
                      : () => context.push('/review/session'),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, AppSpace.sm, 4, 0),
          child: Text(
            'Each lesson adds recall cards once you start reading it. '
            'Up to ${settings.newCardsPerDay} new cards a day; change this in '
            'Settings.',
            style: t.footnote.copyWith(color: c.secondaryLabel),
          ),
        ),
      ]);
      if (course != null && summary.byDeck.isNotEmpty) {
        children.add(
          InsetSection(
            header: 'By module',
            children: [
              for (final m in course.modules)
                if (summary.byDeck[m.id] case final d?)
                  ListRow(
                    title: '${m.code}  ${m.title}',
                    subtitle: '${d.due} due · ${d.fresh} new',
                    onTap: d.due + d.fresh == 0
                        ? null
                        : () => context.push('/review/session?deck=${m.id}'),
                  ),
            ],
          ),
        );
      }
    }
    children.add(const SizedBox(height: AppSpace.xxl));
    return AppPage(
      title: 'Review',
      showBack: false,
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

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Expanded(
      child: Semantics(
        label: '$label: $value',
        child: ExcludeSemantics(
          child: Column(
            children: [
              Text(
                '$value',
                style: t.title1.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(label, style: t.footnote.copyWith(color: c.secondaryLabel)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A review session: front → Show answer → rate (Again/Hard/Good/Easy).
/// Keyboard: Space reveals, 1–4 rate, ⌘/Ctrl+Z undoes.
class ReviewSessionScreen extends ConsumerStatefulWidget {
  const ReviewSessionScreen({super.key, this.deck});
  final String? deck;

  @override
  ConsumerState<ReviewSessionScreen> createState() =>
      _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends ConsumerState<ReviewSessionScreen> {
  late final ReviewRepository _repo = ref.read(reviewRepositoryProvider);
  List<ReviewCard>? _queue;
  int _index = 0;
  bool _revealed = false;
  final _done = <Rating>[];
  final _history = <(int logId, int index, ReviewCard card)>[];
  DateTime _shownAt = DateTime.now();
  final _start = DateTime.now();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    final perDay = ref.read(settingsProvider).newCardsPerDay;
    _repo.session(newPerDay: perDay, deck: widget.deck).then((q) {
      if (mounted) setState(() => _queue = q);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  ReviewCard? get _card {
    final q = _queue;
    return q == null || _index >= q.length ? null : q[_index];
  }

  void _reveal() {
    if (_card == null || _revealed) return;
    setState(() => _revealed = true);
    SemanticsService.sendAnnouncement(
      View.of(context),
      'Answer shown',
      Directionality.of(context),
    );
  }

  Future<void> _rate(Rating r) async {
    final card = _card;
    if (card == null || !_revealed) return;
    unawaited(HapticFeedback.selectionClick());
    final logId = await _repo.rate(
      card,
      r,
      took: DateTime.now().difference(_shownAt),
    );
    if (!mounted) return;
    setState(() {
      _history.add((logId, _index, card));
      _done.add(r);
      // "Again" brings the card back later in this session.
      if (r == Rating.again) {
        _queue!.add(
          ReviewCard(
            id: card.id,
            deck: card.deck,
            lessonId: card.lessonId,
            front: card.front,
            back: card.back,
            schedule: Sm2Scheduler.rate(card.schedule, r, DateTime.now()),
          ),
        );
      }
      _index++;
      _revealed = false;
      _shownAt = DateTime.now();
    });
    if (_card == null) {
      unawaited(
        trackEvent(ref, 'review_session_completed', {'cards': _done.length}),
      );
      await maybeAskForReminders(context, ref);
    }
  }

  Future<void> _undo() async {
    if (_history.isEmpty) return;
    final (logId, index, card) = _history.removeLast();
    await _repo.undo(logId);
    if (!mounted) return;
    setState(() {
      if (_done.isNotEmpty && _done.removeLast() == Rating.again) {
        _queue!.removeLast();
      }
      _queue![index] = card;
      _index = index;
      _revealed = true;
    });
    showToast(context, 'Rating undone', icon: CupertinoIcons.arrow_uturn_left);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final q = _queue;
    final card = _card;
    final course = ref.watch(courseProvider).value;
    final pad = contentPadding(context, maxWidth: 680);
    Widget body;
    if (q == null) {
      body = const Center(child: AppSpinner());
    } else if (q.isEmpty) {
      body = EmptyState(
        icon: CupertinoIcons.checkmark_seal,
        title: 'Nothing to review',
        message: 'Start reading a lesson to add its recall cards.',
        action: AppButton(
          label: 'Done',
          style: AppButtonStyle.tinted,
          onPressed: () => context.pop(),
        ),
      );
    } else if (card == null) {
      final good = _done
          .where((r) => r == Rating.good || r == Rating.easy)
          .length;
      final mins = DateTime.now().difference(_start).inMinutes;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.xl),
          Icon(CupertinoIcons.checkmark_seal_fill, size: 56, color: c.success),
          const SizedBox(height: AppSpace.md),
          Text(
            'Session complete',
            textAlign: TextAlign.center,
            style: t.title2,
          ),
          const SizedBox(height: 4),
          Text(
            '${plural(_done.length, 'review')} · '
            '${_done.isEmpty ? 0 : (good * 100 / _done.length).round()}% Good or Easy · '
            '${mins < 1 ? 'under a minute' : '$mins min'}',
            textAlign: TextAlign.center,
            style: t.subheadline.copyWith(color: c.secondaryLabel),
          ),
          const SizedBox(height: AppSpace.lg),
          AppButton(
            label: 'Done',
            expand: true,
            onPressed: () => context.pop(),
          ),
          if (_history.isNotEmpty)
            AppButton(
              label: 'Undo last rating',
              style: AppButtonStyle.plain,
              onPressed: _undo,
            ),
        ],
      );
    } else {
      final lesson = card.lessonId == null
          ? null
          : course?.lessonById[card.lessonId!];
      final previews = {
        for (final r in Rating.values)
          r: Sm2Scheduler.preview(card.schedule, r, DateTime.now()),
      };
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.sm),
          Text(
            '${_index + 1} of ${q.length}',
            textAlign: TextAlign.center,
            style: t.footnote.copyWith(
              color: c.secondaryLabel,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          DecoratedBox(
            decoration: ShapeDecoration(
              color: c.surface,
              shape: AppRadii.shape(AppRadii.card),
              shadows: [
                BoxShadow(
                  color: c.shadow,
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (lesson != null)
                    Text(
                      '${lesson.code} · ${lesson.title}'.toUpperCase(),
                      style: t.caption.copyWith(
                        color: c.secondaryLabel,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (card.isNew)
                    Text(
                      'NEW',
                      style: t.caption.copyWith(
                        color: c.tint,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(height: AppSpace.sm),
                  BlockList(
                    blocks: card.front,
                    idPrefix: 'front-${card.id}',
                    style: t.title3.copyWith(fontWeight: FontWeight.w600),
                  ),
                  AnimatedSize(
                    duration: context.reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: !_revealed
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: AppSpace.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  height:
                                      1 /
                                      MediaQuery.devicePixelRatioOf(context),
                                  child: ColoredBox(color: c.separator),
                                ),
                                const SizedBox(height: AppSpace.md),
                                BlockList(
                                  blocks: card.back,
                                  idPrefix: 'back-${card.id}',
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          if (!_revealed)
            AppButton(label: 'Show answer', expand: true, onPressed: _reveal)
          else
            Row(
              children: [
                for (final r in Rating.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _RateButton(
                        rating: r,
                        preview: previews[r]!,
                        onTap: () => _rate(r),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: AppSpace.xxl),
        ],
      );
    }
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): _reveal,
        const SingleActivator(LogicalKeyboardKey.digit1): () =>
            _rate(Rating.again),
        const SingleActivator(LogicalKeyboardKey.digit2): () =>
            _rate(Rating.hard),
        const SingleActivator(LogicalKeyboardKey.digit3): () =>
            _rate(Rating.good),
        const SingleActivator(LogicalKeyboardKey.digit4): () =>
            _rate(Rating.easy),
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): _undo,
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undo,
      },
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        child: AppPage(
          title: 'Review',
          largeTitle: false,
          maxContentWidth: 680,
          actions: [
            if (_history.isNotEmpty && card != null)
              AppIconButton(
                icon: CupertinoIcons.arrow_uturn_left,
                label: 'Undo last rating',
                onPressed: _undo,
              ),
          ],
          slivers: [
            SliverPadding(
              padding: pad,
              sliver: SliverToBoxAdapter(child: body),
            ),
          ],
        ),
      ),
    );
  }
}

class _RateButton extends StatelessWidget {
  const _RateButton({
    required this.rating,
    required this.preview,
    required this.onTap,
  });
  final Rating rating;
  final String preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final (label, color) = switch (rating) {
      Rating.again => ('Again', c.danger),
      Rating.hard => ('Hard', c.warning),
      Rating.good => ('Good', c.successText),
      Rating.easy => ('Easy', c.tint),
    };
    return Pressable(
      onPressed: onTap,
      semanticLabel: '$label, next review in $preview',
      excludeSemantics: true,
      minTouchTarget: true,
      borderRadius: AppRadii.cell,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: color.withValues(alpha: c.isDark ? 0.22 : 0.12),
          shape: AppRadii.shape(AppRadii.cell),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Text(
                label,
                style: t.subheadline.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(preview, style: t.caption.copyWith(color: c.secondaryLabel)),
            ],
          ),
        ),
      ),
    );
  }
}
