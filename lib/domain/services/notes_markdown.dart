import '../models/note.dart';

/// Exports notes as Markdown, grouped by lesson in course order. Images are
/// referenced by caption only (the files stay on the device).
String notesToMarkdown(
  List<Note> notes, {
  required Map<String, String> lessonTitles,
  Map<String, int> lessonOrder = const {},
  DateTime? exportedAt,
}) {
  final groups = <String?, List<Note>>{};
  for (final n in notes) {
    (groups[lessonTitles.containsKey(n.topicId) ? n.topicId : null] ??= []).add(
      n,
    );
  }
  final keys = groups.keys.toList()
    ..sort(
      (a, b) =>
          (lessonOrder[a] ?? 1 << 20).compareTo(lessonOrder[b] ?? 1 << 20),
    );
  String two(int v) => v.toString().padLeft(2, '0');
  final out = StringBuffer('# Sysarch notes\n');
  if (exportedAt != null) {
    out.write(
      '\nExported ${exportedAt.year}-${two(exportedAt.month)}-'
      '${two(exportedAt.day)}. ${notes.length} '
      '${notes.length == 1 ? 'note' : 'notes'}.\n',
    );
  }
  for (final k in keys) {
    out.write('\n## ${k == null ? 'General' : lessonTitles[k]}\n');
    final list = groups[k]!..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final n in list) {
      out.write('\n');
      if (n.hasQuote) {
        for (final line in n.quote!.trim().split('\n')) {
          out.write('> ${line.trim()}\n');
        }
        if (n.kind == NoteKind.highlight) {
          out.write('>\n> *Highlight (${n.color.label.toLowerCase()})*\n');
        }
        if (n.hasBody || n.hasImage) out.write('\n');
      }
      if (n.hasImage) {
        final caption = (n.imageCaption ?? '').trim();
        out.write('*Figure: ${caption.isEmpty ? 'saved image' : caption}*\n');
        if (n.hasBody) out.write('\n');
      }
      if (n.hasBody) out.write('${n.body.trim()}\n');
      out.write('\n---\n');
    }
  }
  return out.toString();
}
