/// What a note card shows of a markdown note body: the first [maxLines]
/// non-empty lines as typed (one per row), and how many lines are left out.
typedef NoteSnippet = ({String text, int hiddenLines});

/// Lines are kept as the user typed them ("tomat", "wortel", "brokoli").
/// Markdown that reads as noise in a preview is dropped: heading hashes,
/// quote marks, bold/italic markers and inline code ticks. List markers
/// ("- ", "1. ") stay, since they are part of how the list reads.
NoteSnippet noteSnippet(String body, {int maxLines = 3}) {
  final lines = [
    for (final raw in body.split('\n'))
      if (_clean(raw) case final line when line.isNotEmpty) line,
  ];
  final shown = lines.take(maxLines).toList();
  return (text: shown.join('\n'), hiddenLines: lines.length - shown.length);
}

String _clean(String line) => line
    .trim()
    .replaceFirst(RegExp(r'^#{1,6}\s+'), '')
    .replaceFirst(RegExp(r'^>\s?'), '')
    .replaceAll(RegExp(r'\*\*|__|`'), '')
    .trim();
