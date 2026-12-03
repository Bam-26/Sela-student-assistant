import 'item.dart';

/// Compare-and-swap transaction, also used in reverse for safe Undo.
/// Every touched id's expected value (including absence) is checked.
class ItemChange {
  const ItemChange({required this.before, required this.after});
  final List<Item> before;
  final List<Item> after;
  ItemChange get reversed => ItemChange(before: after, after: before);
}
