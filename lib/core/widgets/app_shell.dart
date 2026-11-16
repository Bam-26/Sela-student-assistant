import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../haptics.dart';
import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';

/// Scaffold with Sela's navy bottom bar around the active tab. The active
/// tab is cut out of the bar in the page's own color.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// Matches the navigation bar's height in the theme.
  static const double _barHeight = 62;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final tabs = [
      (Icons.wb_sunny_outlined, Icons.wb_sunny, l10n.tabToday),
      (Icons.calendar_month_outlined, Icons.calendar_month, l10n.tabCalendar),
      (Icons.bookmark_border, Icons.bookmark, l10n.tabSomeday),
      (
        Icons.account_balance_wallet_outlined,
        Icons.account_balance_wallet,
        l10n.tabMoney,
      ),
      (Icons.more_horiz, Icons.more_horiz, l10n.tabMore),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: ColoredBox(
        color: t.chrome,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth / tabs.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: reduce
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  top: 0,
                  height: _barHeight - 4,
                  left: width * shell.currentIndex + 2,
                  width: width - 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.background,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(SelaRadii.block),
                      ),
                    ),
                  ),
                ),
                NavigationBar(
                  selectedIndex: shell.currentIndex,
                  onDestinationSelected: (i) {
                    if (i != shell.currentIndex) Haptics.select();
                    shell.goBranch(i, initialLocation: i == shell.currentIndex);
                  },
                  destinations: [
                    for (final (icon, selected, label) in tabs)
                      NavigationDestination(
                        icon: Icon(icon),
                        selectedIcon: Icon(selected),
                        label: label,
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
