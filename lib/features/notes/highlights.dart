import 'dart:math' as math;

import 'package:flutter/rendering.dart' show SelectionStatus;
import 'package:flutter/widgets.dart';

import '../../domain/models/note.dart';

/// Background fill for highlighted text. Apple system hues, translucent so
/// the text keeps full contrast in light and dark appearance.
Color highlightFill(HighlightColor color, {required bool dark}) {
  final base = switch (color) {
    HighlightColor.yellow => const Color(0xFFFFD60A),
    HighlightColor.green => const Color(0xFF30D158),
    HighlightColor.blue => const Color(0xFF0A84FF),
    HighlightColor.pink => const Color(0xFFFF375F),
    HighlightColor.purple => const Color(0xFFBF5AF2),
  };
  final alpha = switch (color) {
    HighlightColor.yellow => dark ? 0.34 : 0.45,
    _ => dark ? 0.32 : 0.24,
  };
  return base.withValues(alpha: alpha);
}

/// Solid swatch (color picker, note card edge).
Color highlightSwatch(HighlightColor color) => switch (color) {
  HighlightColor.yellow => const Color(0xFFFFCC00),
  HighlightColor.green => const Color(0xFF34C759),
  HighlightColor.blue => const Color(0xFF007AFF),
  HighlightColor.pink => const Color(0xFFFF2D55),
  HighlightColor.purple => const Color(0xFFAF52DE),
};

/// One highlighted range inside a block of lesson text.
@immutable
class BlockHighlight {
  const BlockHighlight({
    required this.noteId,
    required this.anchor,
    required this.color,
  });
  final String noteId;
  final TextAnchor anchor;
  final HighlightColor color;

  @override
  bool operator ==(Object other) =>
      other is BlockHighlight &&
      other.noteId == noteId &&
      other.anchor == anchor &&
      other.color == color;

  @override
  int get hashCode => Object.hash(noteId, anchor, color);
}

/// Groups the highlights of a lesson by block ID.
Map<String, List<BlockHighlight>> highlightsByBlock(Iterable<Note> notes) {
  final out = <String, List<BlockHighlight>>{};
  for (final n in notes) {
    for (final a in n.anchors) {
      (out[a.blockId] ??= []).add(
        BlockHighlight(noteId: n.id, anchor: a, color: n.color),
      );
    }
  }
  return out;
}

/// Knows which block of lesson text holds which part of the current
/// selection. Every highlightable text block registers here while visible.
class SelectionRegistry {
  final _entries = <String, _Entry>{};

  void register(
    String blockId,
    String sectionId,
    SelectionListenerNotifier notifier,
    String Function() text,
  ) {
    _entries[blockId] = _Entry(sectionId, notifier, text);
  }

  void unregister(String blockId, SelectionListenerNotifier notifier) {
    if (_entries[blockId]?.notifier == notifier) _entries.remove(blockId);
  }

  /// The selected text as anchors, in reading order. [sectionOrder] lists
  /// the lesson's section IDs top to bottom.
  ({String? sectionId, List<TextAnchor> anchors}) collect(
    List<String> sectionOrder,
  ) {
    final found = <(String, List<int>, TextAnchor)>[];
    for (final MapEntry(key: id, value: e) in _entries.entries) {
      if (!e.notifier.registered) continue;
      final details = e.notifier.selection;
      final range = details.range;
      if (details.status != SelectionStatus.uncollapsed || range == null) {
        continue;
      }
      final text = e.text();
      final start = math.min(range.startOffset, range.endOffset);
      final end = math.min(
        math.max(range.startOffset, range.endOffset),
        text.length,
      );
      if (end <= start) continue;
      final slice = text.substring(start, end);
      if (slice.trim().isEmpty) continue;
      found.add((
        e.sectionId,
        _path(id, e.sectionId),
        TextAnchor(blockId: id, start: start, end: end, text: slice),
      ));
    }
    if (found.isEmpty) return (sectionId: null, anchors: const []);
    int sectionIndex(String s) {
      final i = sectionOrder.indexOf(s);
      return i < 0 ? 1 << 20 : i;
    }

    found.sort((a, b) {
      final s = sectionIndex(a.$1).compareTo(sectionIndex(b.$1));
      if (s != 0) return s;
      final pa = a.$2, pb = b.$2;
      for (var i = 0; i < math.min(pa.length, pb.length); i++) {
        final c = pa[i].compareTo(pb[i]);
        if (c != 0) return c;
      }
      return pa.length.compareTo(pb.length);
    });
    return (sectionId: found.first.$1, anchors: [for (final f in found) f.$3]);
  }

  static List<int> _path(String blockId, String sectionId) {
    final rest = blockId.startsWith('$sectionId/')
        ? blockId.substring(sectionId.length + 1)
        : blockId;
    return [for (final p in rest.split('/')) int.tryParse(p) ?? 0];
  }
}

class _Entry {
  _Entry(this.sectionId, this.notifier, this.text);
  final String sectionId;
  final SelectionListenerNotifier notifier;
  final String Function() text;
}

/// The section a block belongs to (set by the reader's section view).
class SectionScope extends InheritedWidget {
  const SectionScope({
    super.key,
    required this.sectionId,
    required super.child,
  });
  final String sectionId;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SectionScope>()?.sectionId;

  @override
  bool updateShouldNotify(SectionScope old) => old.sectionId != sectionId;
}

/// Highlights of the open lesson, plus how to report taps and selections.
class HighlightScope extends InheritedWidget {
  const HighlightScope({
    super.key,
    required this.byBlock,
    required this.registry,
    required this.onTapHighlight,
    required super.child,
  });

  final Map<String, List<BlockHighlight>> byBlock;
  final SelectionRegistry registry;
  final void Function(String noteId) onTapHighlight;

  static HighlightScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HighlightScope>();

  @override
  bool updateShouldNotify(HighlightScope old) =>
      !_sameHighlights(old.byBlock, byBlock) ||
      old.registry != registry ||
      old.onTapHighlight != onTapHighlight;

  static bool _sameHighlights(
    Map<String, List<BlockHighlight>> a,
    Map<String, List<BlockHighlight>> b,
  ) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      final other = b[e.key];
      if (other == null || other.length != e.value.length) return false;
      for (var i = 0; i < other.length; i++) {
        if (other[i] != e.value[i]) return false;
      }
    }
    return true;
  }
}

/// Resolved highlight ranges for one block's text, sorted by start.
List<(int, int, BlockHighlight)> resolveHighlights(
  String text,
  List<BlockHighlight>? highlights,
) {
  if (highlights == null || highlights.isEmpty) return const [];
  final out = <(int, int, BlockHighlight)>[];
  for (final h in highlights) {
    final r = h.anchor.resolveIn(text);
    if (r != null) out.add((r.$1, r.$2, h));
  }
  out.sort((a, b) => a.$1.compareTo(b.$1));
  return out;
}
