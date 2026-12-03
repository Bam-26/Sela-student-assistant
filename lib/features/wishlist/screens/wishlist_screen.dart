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
import '../../../core/widgets/today_button.dart';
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
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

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
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 52,
        titleSpacing: 0,
        title: Text(l10n.tabSomeday),
        actions: const [TodayButton()],
      ),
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
          : _list(l10n, items.requireValue),
    );
  }

  Widget _list(AppLocalizations l10n, List<Item> items) {
    final currency = ref.watch(
      settingsProvider.select((s) => s.value?.currency ?? 'MYR'),
    );
    final view = wishlistView(items, filter: _filter, currency: currency);
    final query = _search.text.trim().toLowerCase();
    final results = view.active
        .where((item) => item.title.toLowerCase().contains(query))
        .toList();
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
        TextField(
          key: const ValueKey('wishSearch'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.wishSearchHint,
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    key: const ValueKey('wishSearchClear'),
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => setState(_search.clear),
                  ),
          ),
        ),
        const SizedBox(height: SelaSpacing.md),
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
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: t.inkMuted),
            ),
          ),
        const SizedBox(height: SelaSpacing.md),
        if (results.isEmpty && query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: SelaSpacing.xl),
            child: Text(
              l10n.searchNoResults,
              key: const ValueKey('wishSearchEmpty'),
              textAlign: TextAlign.center,
              style: TextStyle(color: t.inkMuted),
            ),
          )
        else if (view.active.isEmpty)
          _empty(l10n)
        else
          for (final item in results) WishRow(item: item),
      ],
    );
  }

  Widget _empty(AppLocalizations l10n) => EmptyState(
    message: l10n.emptySomeday,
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
}
