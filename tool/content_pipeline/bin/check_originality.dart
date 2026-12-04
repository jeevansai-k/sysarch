/// Flags course text that shares long word runs with the source books.
///
///   dart run bin/check_originality.dart BOOK_TEXT_DIR [--n 8]
///
/// BOOK_TEXT_DIR holds plain-text extracts of the books (for example made
/// with `pdftotext`). They stay on your machine; never commit them. Exits 1
/// when any lesson or module file shares a run of N+ words (default 8).
library;

import 'dart:io';

import 'package:path/path.dart' as p;

final _word = RegExp(r"[a-z0-9]+(?:['’][a-z]+)?");

List<String> words(String s) =>
    _word.allMatches(s.toLowerCase()).map((m) => m.group(0)!).toList();

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('usage: check_originality <book-text-dir> [--n 8]');
    exitCode = 2;
    return;
  }
  final n = args.contains('--n') ? int.parse(args[args.indexOf('--n') + 1]) : 8;
  final root = p.normalize(
    p.join(p.dirname(Platform.script.toFilePath()), '..', '..', '..'),
  );
  final grams = <String, String>{};
  for (final f in Directory(args.first).listSync().whereType<File>()) {
    final w = words(f.readAsStringSync());
    for (var i = 0; i + n <= w.length; i++) {
      grams.putIfAbsent(
        w.sublist(i, i + n).join(' '),
        () => p.basename(f.path),
      );
    }
  }
  stdout.writeln('Book $n-grams: ${grams.length}');
  var hits = 0;
  final files = <File>[
    for (final dir in ['lessons', 'modules'])
      if (Directory(p.join(root, 'content', dir)).existsSync())
        ...Directory(
          p.join(root, 'content', dir),
        ).listSync(recursive: true).whereType<File>(),
  ]..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    var raw = f.readAsStringSync();
    // Skip front matter: its refs are citations (book section titles).
    if (raw.startsWith('---\n')) {
      final end = raw.indexOf('\n---\n', 4);
      if (end > 0) raw = raw.substring(end + 5);
    }
    final text = raw.replaceAll(
      RegExp(r'^\s*[a-z]+:\s', multiLine: true),
      ' ',
    );
    final w = words(text);
    final found = <String>{};
    for (var i = 0; i + n <= w.length; i++) {
      final g = w.sublist(i, i + n).join(' ');
      final book = grams[g];
      if (book != null) found.add('"$g" ($book)');
    }
    if (found.isNotEmpty) {
      hits += found.length;
      stdout.writeln('${p.relative(f.path, from: root)}:');
      for (final x in found.take(10)) {
        stdout.writeln('  $x');
      }
    }
  }
  stdout.writeln(
    hits == 0 ? 'No shared runs of $n+ words.' : '$hits shared run(s).',
  );
  if (hits > 0) exitCode = 1;
}
