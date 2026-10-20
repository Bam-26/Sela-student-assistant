import '../entities/course.dart';
import 'parse_result.dart';
import 'text_scan.dart';

const _stopWords = {
  'and',
  'the',
  'for',
  'with',
  'into',
  'introduction',
  'intro',
  'principles',
  'fundamentals',
  'advanced',
  'basic',
  'dan',
  'untuk',
  'pengantar',
  'dasar',
  'kelas',
  'class',
  'project',
  'design',
  'system',
  'systems',
};

/// Finds a course mentioned by code (`SWE403`, `swe 403`), full title
/// ("Data Mining") or a distinctive title word that only one course has.
/// Highlights the match (it stays in the title).
Course? matchCourse(TextScan scan, List<Course> courses) {
  if (courses.isEmpty) return null;
  for (final c in courses) {
    final code = c.code.trim();
    if (code.isEmpty) continue;
    final spaced = RegExp.escape(
      code,
    ).replaceAllMapped(RegExp(r'([A-Za-z])(\d)'), (m) => '${m[1]}\\s?${m[2]}');
    final m = scan.firstFree(rx('$wb$spaced$we'));
    if (m != null) return _hit(scan, m.start, m.end, c);
  }
  for (final c in courses) {
    final title = c.title.trim();
    if (title.isEmpty) continue;
    final pattern = title.split(RegExp(r'\s+')).map(RegExp.escape).join(r'\s+');
    final m = scan.firstFree(rx('$wb$pattern$we'));
    if (m != null) return _hit(scan, m.start, m.end, c);
  }
  // Distinctive words: in exactly one course title.
  final owners = <String, Set<Course>>{};
  for (final c in courses) {
    for (final w in _words(c.title)) {
      owners.putIfAbsent(w, () => {}).add(c);
    }
  }
  final hits = <Course, List<RegExpMatch>>{};
  for (final entry in owners.entries) {
    if (entry.value.length != 1) continue;
    final m = scan.firstFree(rx('$wb${RegExp.escape(entry.key)}$we'));
    if (m != null) hits.putIfAbsent(entry.value.single, () => []).add(m);
  }
  if (hits.isEmpty) return null;
  final ranked = hits.entries.toList()
    ..sort((a, b) => b.value.length.compareTo(a.value.length));
  if (ranked.length > 1 && ranked[0].value.length == ranked[1].value.length) {
    return null;
  }
  final best = ranked.first;
  for (final m in best.value) {
    scan.claim(m.start, m.end, SpanKind.course, remove: false);
  }
  return best.key;
}

Course _hit(TextScan scan, int start, int end, Course c) {
  scan.claim(start, end, SpanKind.course, remove: false);
  return c;
}

Iterable<String> _words(String title) => title
    .toLowerCase()
    .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
    .where((w) => w.length >= 4 && !_stopWords.contains(w));
