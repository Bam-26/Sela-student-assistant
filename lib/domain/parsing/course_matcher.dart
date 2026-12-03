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
/// ("Data Mining"), a short name only one course has (title initials like
/// `FYP`, or the code's letters) or distinctive title words.
///
/// One distinctive word is enough only when [oneWord] is set (the text is
/// clearly about a class: "kelas ganti Mining"). Otherwise it takes two, so
/// "tugas big data" does not become Data Mining on the word "data".
/// Highlights the match (it stays in the title).
Course? matchCourse(
  TextScan scan,
  List<Course> courses, {
  bool oneWord = true,
}) {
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
  final short = _shortNameOwners(courses);
  for (final entry in short.entries) {
    if (entry.value.length != 1) continue;
    final m = scan.firstFree(rx('$wb${RegExp.escape(entry.key)}$we'));
    if (m != null) return _hit(scan, m.start, m.end, entry.value.single);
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
  if (!oneWord && best.value.length < 2) return null;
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

/// Short names (3+ letters): title initials ("Final Year Project" → `fyp`)
/// and the code's letter prefix (`FYP401` → `fyp`), with their courses.
Map<String, Set<Course>> _shortNameOwners(List<Course> courses) {
  final owners = <String, Set<Course>>{};
  for (final c in courses) {
    final initials = c.title
        .split(RegExp(r'[^\p{L}]+', unicode: true))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0])
        .join()
        .toLowerCase();
    final prefix =
        RegExp(r'^\p{L}+', unicode: true).stringMatch(c.code.trim()) ?? '';
    for (final name in {initials, prefix.toLowerCase()}) {
      if (name.length >= 3) owners.putIfAbsent(name, () => {}).add(c);
    }
  }
  return owners;
}
