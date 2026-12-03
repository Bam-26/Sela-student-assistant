import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/note_snippet.dart';

void main() {
  test('keeps typed lines, one per row', () {
    final s = noteSnippet('tomat\nwortel\nbrokoli');
    expect(s.text, 'tomat\nwortel\nbrokoli');
    expect(s.hiddenLines, 0);
  });

  test('shows at most three lines and counts the rest', () {
    final body = List.generate(10, (i) => 'item ${i + 1}').join('\n');
    final s = noteSnippet(body);
    expect(s.text, 'item 1\nitem 2\nitem 3');
    expect(s.hiddenLines, 7);
  });

  test('skips blank lines and Windows line endings', () {
    final s = noteSnippet('\r\ntomat\r\n\r\n  wortel  \r\n');
    expect(s.text, 'tomat\nwortel');
    expect(s.hiddenLines, 0);
  });

  test('drops markdown noise but keeps list markers', () {
    final s = noteSnippet('# Builds\n> tip\nUse **multi-stage** `docker`\n- a');
    expect(s.text, 'Builds\ntip\nUse multi-stage docker');
    expect(s.hiddenLines, 1);
  });

  test('an empty body has no snippet', () {
    expect(noteSnippet('  \n \n'), (text: '', hiddenLines: 0));
  });
}
