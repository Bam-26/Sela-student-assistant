import 'parse_result.dart';

/// The input text plus the spans already claimed by earlier parser steps,
/// so later steps never read the same characters twice.
class TextScan {
  TextScan(this.text);

  final String text;
  final List<MatchedSpan> spans = [];

  /// Spans removed from the title (dates, times, venue, money…).
  final List<(int, int)> _removed = [];

  bool isFree(int start, int end) =>
      !_removed.any((r) => start < r.$2 && end > r.$1) &&
      !spans.any((s) => s.overlaps(start, end) && s.kind != SpanKind.course);

  /// Matches of [pattern] (case-insensitive) that touch no claimed text.
  Iterable<RegExpMatch> free(RegExp pattern) =>
      pattern.allMatches(text).where((m) => isFree(m.start, m.end));

  RegExpMatch? firstFree(RegExp pattern) {
    for (final m in free(pattern)) {
      return m;
    }
    return null;
  }

  /// Records a highlight for [start, end) and (by default) drops it from
  /// the title.
  void claim(int start, int end, SpanKind kind, {bool remove = true}) {
    if (end <= start) return;
    spans.add(MatchedSpan(start, end, kind));
    if (remove) _removed.add((start, end));
  }

  /// Drops [start, end) from the title without highlighting it (fillers).
  void drop(int start, int end) {
    if (end > start) _removed.add((start, end));
  }

  /// The text with removed spans cut out, fillers trimmed and whitespace
  /// collapsed.
  String remainder({Set<String> edgeFillers = const {}}) {
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final cut = _removed.any((r) => i >= r.$1 && i < r.$2);
      buffer.write(cut ? ' ' : text[i]);
    }
    var words = buffer
        .toString()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    bool isFiller(String w) =>
        edgeFillers.contains(_bare(w)) || _bare(w).isEmpty;
    while (words.isNotEmpty && isFiller(words.first)) {
      words = words.sublist(1);
    }
    while (words.isNotEmpty && isFiller(words.last)) {
      words = words.sublist(0, words.length - 1);
    }
    return words
        .join(' ')
        .replaceAll(RegExp(r'\s+([,.;:!?])'), r'$1')
        .replaceAll(RegExp(r'^[\s,.;:\-–]+|[\s,;:\-–]+$'), '');
  }

  /// Spans sorted by position (for the preview's highlighting).
  List<MatchedSpan> sortedSpans() =>
      [...spans]..sort((a, b) => a.start.compareTo(b.start));

  static String _bare(String w) =>
      w.toLowerCase().replaceAll(RegExp(r'^[^\w@#]+|[^\w]+$'), '');
}

/// Case-insensitive, unicode regex helper.
RegExp rx(String source) => RegExp(source, caseSensitive: false, unicode: true);

/// Joins words into a regex alternation, longest first.
String alt(Iterable<String> words) {
  final sorted = [...words]..sort((a, b) => b.length.compareTo(a.length));
  return sorted.map(RegExp.escape).join('|');
}

/// Word boundary that also works next to non-ASCII letters.
const String wb = r'(?<![\p{L}\p{N}])';
const String we = r'(?![\p{L}\p{N}])';
