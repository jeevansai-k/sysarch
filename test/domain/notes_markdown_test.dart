import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/domain/models/note.dart';
import 'package:sysarch/domain/services/notes_markdown.dart';

Note note(
  String id, {
  NoteKind kind = NoteKind.note,
  String body = '',
  String? topic,
  String? quote,
  String? image,
  String? caption,
  int minute = 0,
}) => Note(
  id: id,
  kind: kind,
  body: body,
  createdAt: DateTime(2026, 12, 1, 9, minute),
  updatedAt: DateTime(2026, 12, 1, 9, minute),
  topicId: topic,
  quote: quote,
  imagePath: image,
  imageCaption: caption,
);

void main() {
  test('groups by lesson in course order with quotes, figures and bodies', () {
    final md = notesToMarkdown(
      [
        note('a', topic: 'l2', body: 'Second lesson thought'),
        note(
          'b',
          kind: NoteKind.highlight,
          topic: 'l1',
          quote: 'line one\nline two',
          minute: 2,
        ),
        note(
          'c',
          kind: NoteKind.figure,
          topic: 'l1',
          image: 'c.webp',
          caption: 'Ring diagram',
          body: 'Nice figure',
          minute: 1,
        ),
        note('d', body: 'Loose note'),
      ],
      lessonTitles: const {'l1': '1.1  First', 'l2': '1.2  Second'},
      lessonOrder: const {'l1': 0, 'l2': 1},
      exportedAt: DateTime(2026, 12, 5),
    );
    expect(md, startsWith('# Sysarch notes\n\nExported 2026-12-05. 4 notes.'));
    final first = md.indexOf('## 1.1  First');
    final second = md.indexOf('## 1.2  Second');
    final general = md.indexOf('## General');
    expect(first, greaterThan(0));
    expect(second, greaterThan(first));
    expect(general, greaterThan(second));
    // Figure (created first) before highlight within the lesson.
    expect(
      md.indexOf('*Figure: Ring diagram*'),
      lessThan(md.indexOf('> line one')),
    );
    expect(md, contains('> line one\n> line two\n>\n> *Highlight (yellow)*'));
    expect(md, contains('Nice figure'));
    expect(md, contains('Loose note'));
  });

  test('notes for unknown lessons go under General', () {
    final md = notesToMarkdown([
      note('x', topic: 'gone', body: 'Old'),
    ], lessonTitles: const {});
    expect(md, contains('## General'));
    expect(md, isNot(contains('Exported')));
  });
}
