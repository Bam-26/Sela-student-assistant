import '../entities/item.dart';

/// Notes matching [query], most recently updated first.
///
/// The query is split on whitespace; every word must match. A word starting
/// with `#` matches a tag exactly (case-insensitive); other words match a
/// substring of the title, body or a tag.
List<Item> searchNotes(Iterable<Item> notes, String query) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty && w != '#')
      .toList();
  bool matches(Item note) {
    final tags = note.tags.map((t) => t.toLowerCase()).toList();
    final text = '${note.title}\n${note.body}'.toLowerCase();
    for (final w in words) {
      if (w.startsWith('#')) {
        if (!tags.contains(w.substring(1))) return false;
      } else if (!text.contains(w) && !tags.any((t) => t.contains(w))) {
        return false;
      }
    }
    return true;
  }

  return [
    for (final n in notes)
      if (matches(n)) n,
  ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
}

/// Tags typed as free text: split on commas/whitespace, `#` stripped,
/// duplicates (case-insensitive) dropped, order kept.
List<String> parseTags(String text) {
  final seen = <String>{};
  return [
    for (final raw in text.split(RegExp(r'[,\s]+')))
      if (raw.replaceAll('#', '').trim() case final tag
          when tag.isNotEmpty && seen.add(tag.toLowerCase()))
        tag,
  ];
}
