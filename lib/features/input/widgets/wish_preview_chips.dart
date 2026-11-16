import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entities/item.dart' show WishKind;
import '../../../domain/parsing/parse_result.dart';
import 'chip_editors.dart';
import 'preview_fields.dart';

/// The preview's wish fields: kind, price and link (the place is the shared
/// venue field).
List<Widget> wishPreviewChips(
  BuildContext context, {
  required ParseResult result,
  required String currency,
  required ValueChanged<ParseResult> onChanged,
  required PreviewField field,
}) {
  final l10n = AppLocalizations.of(context);
  final r = result;
  final isThing = r.effectiveWishKind == WishKind.thing;
  final price = r.wishPriceMinor;
  final code = r.wishPriceCurrency ?? currency;
  final host = r.link == null ? null : Uri.tryParse(r.link!)?.host;
  return [
    field(
      'wishKind',
      l10n.labelType,
      isThing ? l10n.wishKindThing : l10n.wishKindActivity,
      () => onChanged(
        r.copyWith(wishKind: isThing ? WishKind.activity : WishKind.thing),
      ),
    ),
    if (isThing)
      field(
        'wishPrice',
        l10n.previewFieldPrice,
        price == null ? null : Fmt.money(context, price, code),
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
    if (host != null) field('wishLink', l10n.previewFieldLink, host, null),
  ];
}
