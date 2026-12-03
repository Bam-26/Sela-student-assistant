import '../entities/item.dart';

/// The segmented control on the Wishlist tab.
enum WishFilter { all, things, activities }

/// What the Wishlist tab shows.
class WishlistView {
  const WishlistView({required this.active, required this.thingsTotalMinor});

  /// Open wishes: starred first, then newest.
  final List<Item> active;

  /// Prices of open things in the settings currency only (same rule as
  /// Money), whatever the filter.
  final int thingsTotalMinor;
}

WishlistView wishlistView(
  List<Item> items, {
  required WishFilter filter,
  required String currency,
}) {
  final wishes = items.where((i) => i.type == ItemType.someday);
  final open = wishes.where((i) => i.boughtAt == null).toList();

  bool shown(Item i) => switch (filter) {
    WishFilter.all => true,
    WishFilter.things => i.isThing,
    WishFilter.activities => !i.isThing,
  };

  final active = open.where(shown).toList()
    ..sort((a, b) {
      if (a.starred != b.starred) return a.starred ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
  var total = 0;
  for (final i in open) {
    if (i.isThing && i.priceCurrency?.toUpperCase() == currency.toUpperCase()) {
      total += i.priceMinor ?? 0;
    }
  }
  return WishlistView(active: active, thingsTotalMinor: total);
}
