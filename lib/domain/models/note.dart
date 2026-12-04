import 'dart:convert';

/// What a note is built around.
enum NoteKind {
  /// Highlighted lesson text (may also carry a written note).
  highlight,

  /// A written note, optionally quoting lesson text.
  note,

  /// A figure saved from a lesson (may also carry a written note).
  figure;

  static NoteKind parse(String? v) =>
      values.firstWhere((k) => k.name == v, orElse: () => NoteKind.note);
}

/// Highlight colors (Apple system palette, applied with transparency).
enum HighlightColor {
  yellow,
  green,
  blue,
  pink,
  purple;

  static HighlightColor parse(String? v) => values.firstWhere(
    (c) => c.name == v,
    orElse: () => HighlightColor.yellow,
  );

  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}

/// Where a highlight sits: a range of characters in one block of lesson
/// text. [text] is kept so the range can be found again if offsets drift.
class TextAnchor {
  const TextAnchor({
    required this.blockId,
    required this.start,
    required this.end,
    required this.text,
  });

  final String blockId;
  final int start;
  final int end;
  final String text;

  Map<String, Object> toJson() => {
    'b': blockId,
    's': start,
    'e': end,
    't': text,
  };

  static TextAnchor fromJson(Map<String, Object?> j) => TextAnchor(
    blockId: j['b']! as String,
    start: (j['s']! as num).toInt(),
    end: (j['e']! as num).toInt(),
    text: j['t'] as String? ?? '',
  );

  static String encodeAll(List<TextAnchor> anchors) =>
      jsonEncode([for (final a in anchors) a.toJson()]);

  static List<TextAnchor> decodeAll(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return [
        for (final e in list) TextAnchor.fromJson(e as Map<String, Object?>),
      ];
    } on Object {
      return const [];
    }
  }

  /// Finds this anchor in [blockText]: the stored range if it still matches,
  /// else the first occurrence of the stored text, else null.
  (int, int)? resolveIn(String blockText) {
    if (start >= 0 &&
        end <= blockText.length &&
        start < end &&
        blockText.substring(start, end) == text) {
      return (start, end);
    }
    if (text.isEmpty) return null;
    final i = blockText.indexOf(text);
    return i < 0 ? null : (i, i + text.length);
  }

  @override
  bool operator ==(Object other) =>
      other is TextAnchor &&
      other.blockId == blockId &&
      other.start == start &&
      other.end == end &&
      other.text == text;

  @override
  int get hashCode => Object.hash(blockId, start, end, text);
}

class Note {
  const Note({
    required this.id,
    required this.kind,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.topicId,
    this.sectionId,
    this.quote,
    this.anchors = const [],
    this.color = HighlightColor.yellow,
    this.imagePath,
    this.imageCaption,
    this.imageAspect,
  });

  final String id;
  final NoteKind kind;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? topicId;
  final String? sectionId;

  /// The highlighted or quoted lesson text.
  final String? quote;
  final List<TextAnchor> anchors;
  final HighlightColor color;

  /// File name in the note-media folder.
  final String? imagePath;
  final String? imageCaption;

  /// Width / height of the saved image.
  final double? imageAspect;

  bool get hasQuote => quote != null && quote!.trim().isNotEmpty;
  bool get hasBody => body.trim().isNotEmpty;
  bool get hasImage => imagePath != null;
}
