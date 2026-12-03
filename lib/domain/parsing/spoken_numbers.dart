/// Number words become digits only beside a time, duration or money cue.
/// Each output character remembers its source range so titles and preview
/// spans still use the user's exact words. Notes bypass this conversion.
class SpokenText {
  SpokenText(this.source) {
    final output = StringBuffer();
    var cursor = 0;
    void append(int start, int end, [String? replacement]) {
      final value = replacement ?? source.substring(start, end);
      output.write(value);
      for (var i = 0; i < value.length; i++) {
        _starts.add(replacement == null ? start + i : start);
        _ends.add(replacement == null ? start + i + 1 : end);
      }
    }

    final protected = RegExp(
      r'(?:https?://|www\.)\S+|[#@][\p{L}\p{N}_-]+',
      caseSensitive: false,
      unicode: true,
    ).allMatches(source).toList();
    for (final match in _phrases.allMatches(source)) {
      if (protected.any((p) => match.start < p.end && match.end > p.start)) {
        continue;
      }
      final words = match.group(0)!.toLowerCase().replaceAll('-', ' ');
      final before = source.substring(0, match.start);
      final after = source.substring(match.end);
      String? replacement;
      if (words.startsWith('setengah ') || words.startsWith('half past ')) {
        final hour = _integer(
          words.replaceFirst(RegExp(r'^(setengah |half past )'), ''),
        );
        if (hour != null && hour >= 1 && hour <= 12) {
          final previous = words.startsWith('setengah ')
              ? (hour + 11) % 12
              : hour;
          replacement = '$previous:30';
        }
      } else if (words == 'setengah' && _durationCue.hasMatch(after)) {
        replacement = '0.5';
      } else {
        final number = _number(words);
        final scaled = RegExp(r'\b(ribu|juta|thousand|million|seribu|sejuta)\b')
            .hasMatch(words);
        if (scaled && _countCue.hasMatch(after)) continue;
        if (number != null &&
            (scaled ||
                _beforeCue.hasMatch(before) ||
                _afterCue.hasMatch(after))) {
          // Keep an explicit money marker: wishlist prices must not become
          // bare counts, and unspent wishes must never become expenses.
          replacement = scaled
              ? '${_digits(number / 1000)}rb'
              : _digits(number);
        } else if (number == null && _timeBefore.hasMatch(before)) {
          final terms = words.split(RegExp(r'\s+'));
          for (var i = 1; i < terms.length; i++) {
            final hour = _integer(terms.take(i).join(' '));
            final minute = _integer(terms.skip(i).join(' '));
            if (hour != null &&
                hour <= 23 &&
                minute != null &&
                minute >= 10 &&
                minute <= 59) {
              replacement = '$hour:$minute';
              break;
            }
          }
        }
      }
      if (replacement == null) continue;
      append(cursor, match.start);
      append(match.start, match.end, replacement);
      cursor = match.end;
    }
    append(cursor, source.length);
    text = output.toString();
  }

  final String source;
  late final String text;
  final _starts = <int>[];
  final _ends = <int>[];

  (int, int) sourceRange(int start, int end) => (
    start < _starts.length ? _starts[start] : source.length,
    end > 0 ? _ends[end - 1] : 0,
  );
}

const _units = {
  'nol': 0,
  'kosong': 0,
  'satu': 1,
  'dua': 2,
  'tiga': 3,
  'empat': 4,
  'lima': 5,
  'enam': 6,
  'tujuh': 7,
  'delapan': 8,
  'lapan': 8,
  'sembilan': 9,
  'sepuluh': 10,
  'sebelas': 11,
  'zero': 0,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
  'eleven': 11,
  'twelve': 12,
  'thirteen': 13,
  'fourteen': 14,
  'fifteen': 15,
  'sixteen': 16,
  'seventeen': 17,
  'eighteen': 18,
  'nineteen': 19,
  'twenty': 20,
  'thirty': 30,
  'forty': 40,
  'fifty': 50,
  'sixty': 60,
  'seventy': 70,
  'eighty': 80,
  'ninety': 90,
};
final _word =
    '(?:${[..._units.keys, 'belas', 'puluh', 'ratus', 'seratus', 'ribu', 'seribu', 'juta', 'sejuta', 'hundred', 'thousand', 'million', 'koma', 'point'].join('|')})';
final _phrases = RegExp(
  '(?<![\\p{L}\\p{N}])(?:setengah(?:\\s+$_word)?|half\\s+past\\s+$_word|$_word)'
  '(?:(?:[\\s-]+|\\s+and\\s+)$_word)*(?![\\p{L}\\p{N}])',
  caseSensitive: false,
  unicode: true,
);
final _beforeCue = RegExp(
  r'(?:\b(?:jam|pukul|pkl|pk|at|until|till|to|sampai|sampe|hingga|selama|for|rm|rp|myr|idr|usd|sgd)|[@$])\s*$',
  caseSensitive: false,
);
final _durationCue = RegExp(
  r'^\s+(?:jam|hours?|hrs?|menit|minit|minutes?|mins?)\b',
  caseSensitive: false,
);
final _timeBefore = RegExp(
  r'(?:\b(?:jam|pukul|at|until|till|sampai|sampe)|@)\s*$',
  caseSensitive: false,
);
final _afterCue = RegExp(
  r'^\s+(?:jam|hours?|hrs?|menit|minit|minutes?|mins?|ringgit|rupiah|rm|rp|myr|idr|usd|sgd|rb|ribu|juta|pagi|siang|sore|petang|malam|malem|am|pm)\b',
  caseSensitive: false,
);
final _countCue = RegExp(
  r'^\s+(?:orang|people|buku|books?|halaman|pages?|bab|chapters?|soal|questions?|ide|ideas?|kali|times|hari|days?|minggu|weeks?|bulan|months?|tahun|years?)\b',
  caseSensitive: false,
);

String _digits(num number) => number == number.roundToDouble()
    ? number.toInt().toString()
    : number.toString();

num? _number(String words) {
  final parts = words.split(RegExp(r'\s+(?:koma|point)\s+'));
  if (parts.length > 2) return null;
  final whole = _integer(parts.first);
  if (whole == null) return null;
  if (parts.length == 1) return whole;
  final decimal = parts.last
      .split(RegExp(r'\s+'))
      .map((w) => _units[w])
      .toList();
  if (decimal.isEmpty || decimal.any((n) => n == null || n > 9)) return null;
  return num.tryParse('$whole.${decimal.join()}');
}

int? _integer(String words) {
  final tokens = words
      .trim()
      .replaceAll('seribu', 'satu ribu')
      .replaceAll('sejuta', 'satu juta')
      .split(RegExp(r'\s+'));
  int? small(List<String> terms) {
    if (terms.isEmpty) return 0;
    final hundred = terms.indexWhere(
      (w) => w == 'ratus' || w == 'hundred' || w == 'seratus',
    );
    if (hundred >= 0) {
      final single = terms[hundred] == 'seratus';
      if ((single && hundred != 0) || (!single && hundred != 1)) return null;
      final count = single ? 1 : _units[terms.first];
      if (count == null || count < 1 || count > 9) return null;
      var rest = terms.sublist(hundred + 1);
      if (rest.isNotEmpty && rest.first == 'and') rest = rest.sublist(1);
      final remainder = small(rest);
      return remainder == null || remainder >= 100
          ? null
          : count * 100 + remainder;
    }
    final first = _units[terms.first];
    if (first == null) return null;
    if (terms.length == 1) return first;
    final second = _units[terms[1]];
    if (terms.length == 2 && terms[1] == 'belas' && first >= 2 && first <= 9) {
      return 10 + first;
    }
    if (terms[1] == 'puluh' && first >= 2 && first <= 9 && terms.length <= 3) {
      final last = terms.length == 2 ? 0 : _units[terms[2]];
      return last != null && last < 10 ? first * 10 + last : null;
    }
    if (terms.length == 2 &&
        first >= 20 &&
        first % 10 == 0 &&
        second != null &&
        second < 10) {
      return first + second;
    }
    return null;
  }

  var total = 0;
  var previousScale = 1000000000;
  var start = 0;
  for (var i = 0; i < tokens.length; i++) {
    final scale = switch (tokens[i]) {
      'million' || 'juta' => 1000000,
      'thousand' || 'ribu' => 1000,
      _ => null,
    };
    if (scale == null) continue;
    final count = small(tokens.sublist(start, i));
    if (count == null || count == 0 || scale >= previousScale) return null;
    total += count * scale;
    previousScale = scale;
    start = i + 1;
  }
  final rest = small(tokens.sublist(start));
  return rest == null || rest >= previousScale ? null : total + rest;
}
