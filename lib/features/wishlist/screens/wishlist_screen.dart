import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/wishlist.dart';
import '../../../domain/entities/item.dart';
import '../../input/providers.dart';
import '../../items/providers.dart';
import '../widgets/wish_editor_sheet.dart';
import '../widgets/wish_row.dart';

/// Wishlist tab: things to buy and activities to do (the route stays
/// `/someday`, the type stays `ItemType.someday`).
class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  WishFilter _filter = WishFilter.all;

  void _add() => showWishEditor(
    context,
    kind: _filter == WishFilter.things ? WishKind.thing : WishKind.activity,
  );

  /// The input bar lives on Today: go there, then fill it.
  void _tryExample(String text) {
    final prefill = ref.read(inputPrefillProvider.notifier);
    context.go(AppRoutes.today);
    WidgetsBinding.instance.addPostFrameCallback((_) => prefill.request(text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(itemsOfTypeProvider(ItemType.someday));
    final now = ref.watch(nowProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabSomeday)),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('wishAdd'),
        tooltip: l10n.wishAdd,
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
      body: !items.hasValue
          ? (items.hasError
                ? ErrorState(
                    onRetry: () =>
                        ref.invalidate(itemsOfTypeProvider(ItemType.someday)),
                  )
                : const LoadingState())
          : _list(l10n, items.requireValue, now),
    );
  }

  Widget _list(AppLocalizations l10n, List<Item> items, DateTime now) {
    final currency = ref.watch(
      settingsProvider.select((s) => s.value?.currency ?? 'MYR'),
    );
    final view = wishlistView(
      items,
      filter: _filter,
      now: now,
      currency: currency,
    );
    final t = SelaTokens.of(context);
    final showTotal =
        _filter != WishFilter.activities && view.thingsTotalMinor > 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.lg,
        SelaSpacing.sm,
        SelaSpacing.lg,
        96,
      ),
      children: [
        SegmentedButton<WishFilter>(
          key: const ValueKey('wishFilter'),
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.padded),
          segments: [
            ButtonSegment(
              value: WishFilter.all,
              label: Text(l10n.wishFilterAll),
            ),
            ButtonSegment(
              value: WishFilter.things,
              label: Text(l10n.wishFilterThings),
            ),
            ButtonSegment(
              value: WishFilter.activities,
              label: Text(l10n.wishFilterActivities),
            ),
          ],
          selected: {_filter},
          onSelectionChanged: (s) => setState(() => _filter = s.first),
        ),
        if (showTotal)
          Padding(
            padding: const EdgeInsets.only(top: SelaSpacing.sm),
            child: Text(
              l10n.wishThingsTotal(
                Fmt.money(context, view.thingsTotalMinor, currency),
              ),
              key: const ValueKey('wishTotal'),
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: t.inkMuted),
            ),
          ),
        const SizedBox(height: SelaSpacing.md),
        if (view.active.isEmpty && view.bought.isEmpty)
          _empty(l10n, now)
        else
          for (final item in view.active) WishRow(item: item),
        if (view.bought.isNotEmpty) _boughtSection(l10n, view.bought),
      ],
    );
  }

  Widget _empty(AppLocalizations l10n, DateTime now) => EmptyState(
    message: l10n.emptySomeday,
    mood: SelaMood.forTime(now),
    action: Wrap(
      alignment: WrapAlignment.center,
      spacing: SelaSpacing.sm,
      runSpacing: SelaSpacing.sm,
      children: [
        for (final (i, example) in [
          l10n.wishExample1,
          l10n.wishExample2,
        ].indexed)
          ActionChip(
            key: ValueKey('wishExample-$i'),
            label: Text(example),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onPressed: () => _tryExample(example),
          ),
      ],
    ),
  );

  Widget _boughtSection(AppLocalizations l10n, List<Item> bought) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ExpansionTile(
      key: const ValueKey('wishBought'),
      title: Text('${l10n.wishBoughtSection} (${bought.length})'),
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      shape: const Border(),
      collapsedShape: const Border(),
      expansionAnimationStyle: reduce ? AnimationStyle.noAnimation : null,
      children: [for (final item in bought) WishRow(item: item)],
    );
  }
}
