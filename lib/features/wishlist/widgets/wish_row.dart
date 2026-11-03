import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/entities/item.dart';
import '../../items/providers.dart';
import '../wish_actions.dart';
import 'wish_editor_sheet.dart';

/// One wish: kind icon, title, meta line, then star, price and the action.
/// Title and controls sit on separate lines so nothing squeezes the title
/// at 360 dp and text scale 1.3. Swipe left deletes, tap edits.
class WishRow extends ConsumerWidget {
  const WishRow({super.key, required this.item});

  final Item item;

  static const _bubblegum = 6;
  static const _mint = 3;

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
    final text = Theme.of(context).textTheme;
    final meta = _meta(l10n);
    final bought = item.boughtAt != null;
    final color = CoursePalette.colors[item.isThing ? _bubblegum : _mint];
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
      onDismissed: (_) => deleteWish(context, ref, item),
      child: Card(
        margin: const EdgeInsets.only(bottom: SelaSpacing.sm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showWishEditor(context, item: item),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SelaSpacing.md,
              SelaSpacing.md,
              SelaSpacing.xs,
              SelaSpacing.xs,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CoursePalette.tint(color, background: t.surface),
                    border: Border.all(color: color, width: 1.5),
                  ),
                  child: Icon(
                    item.isThing
                        ? Icons.shopping_bag_outlined
                        : Icons.explore_outlined,
                    size: 20,
                    color: t.ink,
                    semanticLabel: item.isThing
                        ? l10n.wishKindThing
                        : l10n.wishKindActivity,
                  ),
                ),
                const SizedBox(width: SelaSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: SelaSpacing.sm),
                        child: Text(item.title, style: text.titleSmall),
                      ),
                      if (meta.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 2,
                            right: SelaSpacing.sm,
                          ),
                          child: Text(meta, style: text.bodySmall),
                        ),
                      if (item.link != null) _linkButton(context, l10n),
                      _controls(context, ref, l10n, bought),
                    ],
                  ),
                ),
              ],
            ),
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

  Widget _controls(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    bool bought,
  ) {
    final t = SelaTokens.of(context);
    final actions = ref.read(itemActionsProvider);
    final price = item.priceMinor;
    final currency = item.priceCurrency;
    final actionStyle = TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      tapTargetSize: MaterialTapTargetSize.padded,
    );
    return Row(
      children: [
        if (!bought)
          IconButton(
            key: ValueKey('wishStar-${item.id}'),
            tooltip: item.starred ? l10n.wishUnstar : l10n.wishStar,
            onPressed: () => actions.toggleStar(item),
            icon: Icon(
              item.starred ? Icons.star : Icons.star_border,
              color: item.starred ? t.sunny : t.inkMuted,
            ),
          ),
        const Spacer(),
        if (item.isThing && price != null && currency != null)
          Flexible(
            flex: 4,
            child: Text(
              Fmt.money(context, price, currency),
              key: ValueKey('wishPrice-${item.id}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        if (bought)
          TextButton(
            key: ValueKey('wishUnbuy-${item.id}'),
            style: actionStyle,
            onPressed: () => actions.setBought(item, bought: false),
            child: Text(l10n.wishNotBought),
          )
        else
          TextButton(
            key: ValueKey('wishAction-${item.id}'),
            style: actionStyle,
            onPressed: () => item.isThing
                ? runBought(context, ref, item)
                : runPlan(context, ref, item),
            child: Text(
              item.isThing ? l10n.wishBoughtAction : l10n.wishPlanAction,
            ),
          ),
      ],
    );
  }
}
