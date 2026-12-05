import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/repositories/search_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';

/// Search across lessons, cards, practice and notes. Opened from the Course
/// tab or with ⌘/Ctrl+K anywhere. Enter opens the top result.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});
  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _field = TextEditingController(text: widget.initialQuery);
  final _focus = FocusNode();
  Timer? _debounce;
  SearchScope _scope = SearchScope.all;
  List<SearchHit> _hits = const [];
  List<String> _recent = const [];
  bool _searching = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _field.addListener(_onChanged);
    _loadRecent();
    if (widget.initialQuery.isNotEmpty) _run();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  SearchRepository get _repo => ref.read(searchRepositoryProvider);

  Future<void> _loadRecent() async {
    final r = await _repo.recent();
    if (mounted) setState(() => _recent = r);
  }

  void _onChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), _run);
    setState(() {});
  }

  Future<void> _run() async {
    final q = _field.text;
    final gen = ++_generation;
    if (SearchRepository.buildQuery(q) == null) {
      setState(() {
        _hits = const [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    final hits = await _repo.search(q, scope: _scope);
    if (!mounted || gen != _generation) return;
    setState(() {
      _hits = hits;
      _searching = false;
    });
  }

  Future<void> _open(SearchHit h) async {
    await _repo.remember(_field.text);
    if (!mounted) return;
    final router = GoRouter.of(context);
    String? location;
    switch (h.type) {
      case 'module':
        location = '/learn/module/${h.refId}';
      case 'topic':
        location = '/learn/topic/${h.refId}';
      case 'section' || 'image':
        location =
            '/learn/topic/${h.topicId}?section=${Uri.encodeComponent(h.refId)}';
      case 'card' || 'glossary':
        location = h.topicId.isEmpty ? '/review' : '/learn/topic/${h.topicId}';
      case 'exercise':
        final m = await _repo.moduleForExercise(h.refId);
        location = m == null ? null : '/learn/module/$m/exercise';
      case 'note':
        location = '/notes';
    }
    if (location == null || !mounted) return;
    Navigator.of(context).maybePop();
    if (location.startsWith('/learn/module/') &&
        location.endsWith('/exercise')) {
      unawaited(router.push(location));
    } else {
      router.go(location);
    }
  }

  void _useRecent(String q) {
    _field.text = q;
    _field.selection = TextSelection.collapsed(offset: q.length);
    _focus.requestFocus();
  }

  Future<void> _clearRecent() async {
    await _repo.clearRecent();
    await _loadRecent();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final query = _field.text;
    final hasQuery = SearchRepository.buildQuery(query) != null;

    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppSpace.touch(context.isDesktop),
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  Navigator.of(context).maybePop(),
            },
            child: CupertinoSearchTextField(
              controller: _field,
              focusNode: _focus,
              autofocus: true,
              placeholder: 'Search lessons, cards, practice and notes',
              style: t.body.copyWith(color: c.label),
              borderRadius: BorderRadius.circular(AppRadii.cell),
              onSubmitted: (_) {
                if (_hits.isNotEmpty) _open(_hits.first);
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        AppSegmented<SearchScope>(
          label: 'Search in',
          values: {for (final s in SearchScope.values) s: s.label},
          selected: _scope,
          onChanged: (v) {
            setState(() => _scope = v);
            _run();
          },
        ),
      ],
    );

    final List<Widget> body;
    if (!hasQuery) {
      body = [
        if (_recent.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: CupertinoIcons.search,
              title: 'Search the course',
              message:
                  'Find lessons, review cards, exercises and your notes. '
                  'Tip: press ⌘K or Ctrl+K anywhere to search.',
            ),
          )
        else
          SliverToBoxAdapter(
            child: InsetSection(
              header: 'Recent searches',
              children: [
                for (final r in _recent)
                  ListRow(
                    title: r,
                    leading: Icon(
                      CupertinoIcons.clock,
                      color: c.secondaryLabel,
                      size: 20,
                    ),
                    onTap: () => _useRecent(r),
                  ),
                ListRow(
                  title: 'Clear recent searches',
                  chevron: false,
                  onTap: _clearRecent,
                ),
              ],
            ),
          ),
      ];
    } else if (_hits.isEmpty) {
      body = [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _searching
              ? const Center(child: AppSpinner())
              : EmptyState(
                  icon: CupertinoIcons.search,
                  title: 'No results',
                  message: _scope == SearchScope.all
                      ? 'Try fewer or different words.'
                      : 'Try searching in All.',
                ),
        ),
      ];
    } else {
      body = [
        SliverToBoxAdapter(
          child: Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpace.xs),
              child: Text(
                '${_hits.length}${_hits.length == 50 ? '+' : ''} results',
                style: t.footnote.copyWith(color: c.secondaryLabel),
              ),
            ),
          ),
        ),
        SliverList.builder(
          itemCount: _hits.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: _ResultTile(hit: _hits[i], onTap: () => _open(_hits[i])),
          ),
        ),
      ];
    }

    return AppPage(
      title: 'Search',
      largeTitle: false,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: controls,
          ),
        ),
        ...body,
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.hit, required this.onTap});
  final SearchHit hit;
  final VoidCallback onTap;

  static (IconData, String) _kind(String type) => switch (type) {
    'module' => (CupertinoIcons.square_stack_3d_up, 'Module'),
    'topic' => (CupertinoIcons.book, 'Lesson'),
    'section' => (CupertinoIcons.text_alignleft, 'Section'),
    'image' => (CupertinoIcons.photo, 'Figure'),
    'card' => (CupertinoIcons.rectangle_on_rectangle, 'Review card'),
    'glossary' => (CupertinoIcons.textformat_abc, 'Glossary'),
    'exercise' => (CupertinoIcons.hammer, 'Exercise'),
    'note' => (CupertinoIcons.pencil_outline, 'Note'),
    _ => (CupertinoIcons.doc, 'Result'),
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final (icon, label) = _kind(hit.type);
    final title = hit.title.trim().isEmpty ? label : hit.title.trim();
    final runs = hit.snippetRuns;
    final plain = runs.map((r) => r.$1).join();
    return Semantics(
      button: true,
      label: '$label: $title. $plain',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: c.surface,
            shape: AppRadii.shape(AppRadii.card),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintedIcon(icon: icon, color: c.tint),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label.toUpperCase(),
                        style: t.caption.copyWith(color: c.secondaryLabel),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.headline.copyWith(color: c.label),
                      ),
                      if (plain.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text.rich(
                          TextSpan(
                            children: [
                              for (final (text, match) in runs)
                                TextSpan(
                                  text: text,
                                  style: match
                                      ? TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: c.label,
                                        )
                                      : null,
                                ),
                            ],
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: t.subheadline.copyWith(
                            color: c.secondaryLabel,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
