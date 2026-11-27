/// "1 section", "3 sections".
String plural(int n, String singular, [String? pluralForm]) =>
    '$n ${n == 1 ? singular : (pluralForm ?? '${singular}s')}';

/// Reader-friendly section titles: the source uses headings such as
/// "Disadvantage(s): cache" and "Source(s) and further reading: HTTP".
String displaySectionTitle(String raw) {
  final m = RegExp(
    r'^disadvantage\(s\)\s*:?\s*(.*)$',
    caseSensitive: false,
  ).firstMatch(raw);
  if (m != null) {
    final subject = m.group(1)!.trim();
    return subject.isEmpty ? 'Disadvantages' : 'Disadvantages: $subject';
  }
  final f = RegExp(
    r'^source\(s\) and further reading\s*:?\s*(.*)$',
    caseSensitive: false,
  ).firstMatch(raw);
  if (f != null) {
    final subject = f.group(1)!.trim();
    return subject.isEmpty ? 'Further reading' : 'Further reading: $subject';
  }
  return raw;
}
