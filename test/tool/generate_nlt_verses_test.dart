import 'package:flutter_test/flutter_test.dart';

import '../../tool/generate_nlt_verses.dart';

void main() {
  test('escapes what would break a Dart string', () {
    expect(dartString(r"It's $5 \ ok"), r"'It\'s \$5 \\ ok'");
    expect(dartString('two\nlines'), r"'two\nlines'");
  });

  test('renders a const map', () {
    final file = renderNltVerses({'Ps.23.1': 'The Lord is my shepherd.'});
    expect(file, contains('const nltVerses = <String, String>{'));
    expect(file, contains("'Ps.23.1': 'The Lord is my shepherd.',"));
  });
}
