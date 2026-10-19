/// Parses a user-typed week list like `8, 15` or `8 9-10` into sorted,
/// distinct week numbers in 1..[max]. Junk is ignored, never thrown.
List<int> parseWeekList(String text, {int max = 60}) {
  final weeks = <int>{};
  for (final m in RegExp(
    r'(\d{1,2})\s*(?:[-–]\s*(\d{1,2}))?',
  ).allMatches(text)) {
    final a = int.parse(m.group(1)!);
    final b = int.parse(m.group(2) ?? m.group(1)!);
    for (var w = a < b ? a : b; w <= (a < b ? b : a); w++) {
      if (w >= 1 && w <= max) weeks.add(w);
    }
  }
  return weeks.toList()..sort();
}

/// `[8, 15]` → `8, 15`.
String formatWeekList(List<int> weeks) => weeks.join(', ');
