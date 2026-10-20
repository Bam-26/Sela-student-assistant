import 'parse_result.dart';
import 'text_scan.dart';

/// Room codes like `A3-204`, `A1#102`, `B2-101A`, `LT-3`.
final roomPattern = rx(
  r'(?<![\p{L}\p{N}])[A-Za-z]{1,3}\d{0,2}[-#]\d{1,4}[A-Za-z]?(?![\p{L}\p{N}])',
);

final _token = RegExp(r'\S+');
final _articles = {'the', 'a', 'an'};

/// `di X`, `at X`, `@X`, or a room-like token. The venue is the first word
/// after the cue plus following capitalised/numbered words (max 3).
String? parseVenue(TextScan scan) {
  for (final m in scan.free(
    rx(r'(?:(?<![\p{L}\p{N}])(?:di|at|dekat|near)\s+|@\s*)'),
  )) {
    final words = <RegExpMatch>[];
    for (final t in _token.allMatches(scan.text, m.end)) {
      if (!scan.isFree(t.start, t.end)) break;
      final word = t.group(0)!;
      final isFirst = words.isEmpty;
      final afterArticle =
          words.length == 1 &&
          _articles.contains(words.first.group(0)!.toLowerCase());
      if (!isFirst && !afterArticle && !_startsUpperOrDigit(word)) break;
      if (words.isNotEmpty && t.start > words.last.end + 1) break;
      if (isFirst && t.start != m.end) break;
      words.add(t);
      if (words.length == 3 || word.endsWith(',')) break;
    }
    if (words.isEmpty) continue;
    if (words.length == 1 &&
        _articles.contains(words.first.group(0)!.toLowerCase())) {
      continue;
    }
    final end = words.last.end;
    final venue = _clean(scan.text.substring(words.first.start, end));
    if (venue.isEmpty) continue;
    scan.drop(m.start, words.first.start);
    scan.claim(words.first.start, end, SpanKind.venue);
    return venue;
  }
  final room = scan.firstFree(roomPattern);
  if (room != null) {
    scan.claim(room.start, room.end, SpanKind.venue);
    return room.group(0);
  }
  return null;
}

bool _startsUpperOrDigit(String w) {
  final first = w.substring(0, 1);
  return RegExp(r'\d').hasMatch(first) ||
      (first.toUpperCase() == first && first.toLowerCase() != first);
}

String _clean(String s) => s.replaceAll(RegExp(r'[,.;:!?]+$'), '').trim();
