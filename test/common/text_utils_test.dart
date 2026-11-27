import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/features/common/text_utils.dart';

void main() {
  test('plural', () {
    expect(plural(1, 'section'), '1 section');
    expect(plural(0, 'section'), '0 sections');
    expect(plural(3, 'entry', 'entries'), '3 entries');
  });

  test('displaySectionTitle cleans source headings', () {
    expect(
      displaySectionTitle('Disadvantage(s): cache-aside'),
      'Disadvantages: cache-aside',
    );
    expect(displaySectionTitle('Disadvantage(s)'), 'Disadvantages');
    expect(
      displaySectionTitle('Source(s) and further reading: HTTP'),
      'Further reading: HTTP',
    );
    expect(
      displaySectionTitle('Source(s) and further reading'),
      'Further reading',
    );
    expect(displaySectionTitle('Write-through'), 'Write-through');
  });
}
