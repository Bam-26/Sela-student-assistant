import 'package:flutter/material.dart';

import '../../core/theme/course_palette.dart';
import '../../domain/entities/expense.dart';

/// Color and icon of each expense category (course palette colors, so the
/// Money tab feels like the rest of Sela).
abstract final class CategoryStyle {
  static Color color(ExpenseCategory c) => switch (c) {
    ExpenseCategory.food => CoursePalette.colorAt(0), // coral
    ExpenseCategory.drink => CoursePalette.colorAt(1), // tangerine
    ExpenseCategory.transport => CoursePalette.colorAt(4), // sky
    ExpenseCategory.shopping => CoursePalette.colorAt(6), // bubblegum
    ExpenseCategory.bills => CoursePalette.colorAt(5), // grape
    ExpenseCategory.entertainment => CoursePalette.colorAt(7), // lime
    ExpenseCategory.other => CoursePalette.colorAt(3), // mint
  };

  static IconData icon(ExpenseCategory c) => switch (c) {
    ExpenseCategory.food => Icons.restaurant_outlined,
    ExpenseCategory.drink => Icons.local_cafe_outlined,
    ExpenseCategory.transport => Icons.directions_bus_outlined,
    ExpenseCategory.shopping => Icons.shopping_bag_outlined,
    ExpenseCategory.bills => Icons.receipt_long_outlined,
    ExpenseCategory.entertainment => Icons.sports_esports_outlined,
    ExpenseCategory.other => Icons.category_outlined,
  };
}
