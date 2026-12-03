import '../entities/course.dart';
import '../entities/item.dart';

enum SearchScope { all, task, event, note }

/// Local literal text matching; input is never a regex, SQL or AI prompt.
List<Item> searchItems(
  Iterable<Item> items,
  String query, {
  SearchScope scope = SearchScope.all,
  List<Course> courses = const [],
}) {
  final terms = query
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  if (terms.isEmpty || query.length > 200) return const [];
  final courseNames = {for (final c in courses) c.id: '${c.code} ${c.title}'};
  final result = <Item>[];
  for (final item in items) {
    if (item.type == ItemType.someday ||
        (scope != SearchScope.all && item.type.name != scope.name)) {
      continue;
    }
    final tags = item.tags.map((tag) => '#$tag').join(' ');
    final text =
        '${item.title} ${item.body} $tags ${item.location ?? ''} ${courseNames[item.courseId] ?? ''}'
            .toLowerCase();
    if (terms.every(text.contains)) result.add(item);
  }
  result.sort((a, b) {
    final type = a.type.index.compareTo(b.type.index);
    if (type != 0) return type;
    final done = (a.done ? 1 : 0).compareTo(b.done ? 1 : 0);
    if (done != 0) return done;
    final updated = b.updatedAt.compareTo(a.updatedAt);
    return updated == 0 ? a.id.compareTo(b.id) : updated;
  });
  return result;
}
