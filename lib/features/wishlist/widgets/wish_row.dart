import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/entities/item.dart';
import '../../items/widgets/item_feedback.dart';
import '../wish_actions.dart';
import 'wish_editor_sheet.dart';

/// A compact wish ticket with its action alongside the title and optional details.
/// Swipe left deletes, tap edits; purchase and planning use the existing actions.
class WishRow extends ConsumerWidget {
  const WishRow({super.key, required this.item});

  final Item item;

  String _meta(AppLocalizations l10n) {
    final minutes = item.estimateMinutes;
    return [
      ?item.location,
      if (!item.isThing && minutes != null) Fmt.duration(l10n, minutes),
      ...item.tags.map((tag) => '#$tag'),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final meta = _meta(l10n);
    return Dismissible(
      key: ValueKey('wish-${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.xl),
        decoration: BoxDecoration(
          color: t.danger.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(SelaRadii.block),
        ),
        child: Icon(Icons.delete_outline, color: t.danger),
      ),
      confirmDismiss: (_) async {
        if (await confirmWishDelete(context, item) && context.mounted) {
          await deleteWish(context, ref, item);
        }
        return false;
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Ticket(
          fill: t.surface,
          stubColor: t.surfaceAlt,
          stubWidth: 40,
          minHeight: 68,
          side: BorderSide(color: t.ink),
          tearColor: t.line,
          radius: 3,
          stub: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.isThing
                    ? Icons.shopping_bag_outlined
                    : Icons.explore_outlined,
                size: 16,
                color: t.inkMuted,
              ),
              const SizedBox(height: 6),
              Text(
                item.isThing ? l10n.wishStubBuy : l10n.wishStubTry,
                style: SelaType.display(11, color: t.inkMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          bodyPadding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          onTap: () => showWishEditor(context, item: item),
          body: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: SelaType.display(22, color: t.ink)),
                    if (item.isThing &&
                        item.priceMinor != null &&
                        item.priceCurrency != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        Fmt.money(
                          context,
                          item.priceMinor!,
                          item.priceCurrency!,
                        ),
                        key: ValueKey('wishPrice-${item.id}'),
                        style: SelaType.mono(11, color: t.ink),
                      ),
                    ],
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        meta,
                        style: TextStyle(color: t.inkMuted, fontSize: 12),
                      ),
                    ],
                    if (item.link != null) _linkButton(context, l10n),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _controls(context, ref, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _linkButton(BuildContext context, AppLocalizations l10n) {
    final link = item.link!;
    return Tooltip(
      message: l10n.wishLinkOpen,
      child: TextButton.icon(
        key: ValueKey('wishLink-${item.id}'),
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: const EdgeInsets.only(right: SelaSpacing.sm),
        ),
        onPressed: () => openWishLink(context, link),
        icon: const Icon(Icons.open_in_new, size: 18),
        label: Text(
          Uri.tryParse(link)?.host ?? link,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _controls(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final t = SelaTokens.of(context);
    return Transform.rotate(
      angle: -.035,
      child: OutlinedButton(
        key: ValueKey('wishAction-${item.id}'),
        style: OutlinedButton.styleFrom(
          foregroundColor: t.ink,
          side: BorderSide(color: t.ink),
          minimumSize: const Size(94, 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        ),
        onPressed: () => item.isThing
            ? runBought(context, ref, item)
            : runPlan(context, ref, item),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item.isThing ? l10n.wishBoughtAction : l10n.wishPlanAction),
            const SizedBox(width: 6),
            Icon(item.isThing ? Icons.check : Icons.north_east, size: 14),
          ],
        ),
      ),
    );
  }
}
