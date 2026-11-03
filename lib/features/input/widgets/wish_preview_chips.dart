import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entities/item.dart' show WishKind;
import '../../../domain/parsing/parse_result.dart';
import 'chip_editors.dart';

/// The preview's wish chips, so it reads "Wishlist · Thing · RM350" or
/// "Wishlist · Activity · Cafe Y" (the place is the shared venue chip).
List<Widget> wishPreviewChips(
  BuildContext context, {
  required ParseResult result,
  required String currency,
  required ValueChanged<ParseResult> onChanged,
  required Widget Function(String, IconData, String, VoidCallback) chip,
}) {
  final l10n = AppLocalizations.of(context);
  final r = result;
  final isThing = r.effectiveWishKind == WishKind.thing;
  final price = r.wishPriceMinor;
  final code = r.wishPriceCurrency ?? currency;
  final host = r.link == null ? null : Uri.tryParse(r.link!)?.host;
  return [
    chip(
      'wishKind',
      isThing ? Icons.shopping_bag_outlined : Icons.explore_outlined,
      isThing ? l10n.wishKindThing : l10n.wishKindActivity,
      () => onChanged(
        r.copyWith(wishKind: isThing ? WishKind.activity : WishKind.thing),
      ),
    ),
    if (isThing)
      chip(
        'wishPrice',
        Icons.payments_outlined,
        price == null ? l10n.chipAddAmount : Fmt.money(context, price, code),
        () async {
          final text = await askText(
            context,
            title: '${l10n.wishPrice} ($code)',
            initial: price == null ? '' : amountToText(price, code),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          );
          if (text == null) return;
          final minor = amountFromText(text, code);
          if (minor != null || text.trim().isEmpty) {
            onChanged(
              r.copyWith(
                priceMinor: minor,
                priceCurrency: minor == null ? null : code,
                amountMinor: null,
              ),
            );
          }
        },
      ),
    if (host != null)
      Chip(
        key: const ValueKey('chip-wishLink'),
        avatar: const Icon(Icons.link, size: 18),
        label: Text(host),
      ),
  ];
}
