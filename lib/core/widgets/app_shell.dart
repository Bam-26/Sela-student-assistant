import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../haptics.dart';
import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';

/// Scaffold with Sela's navy bottom bar. The active tab is a rounded box in
/// the page's own color, inset from the bar's edges.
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
      (Icons.checklist_outlined, Icons.checklist, l10n.tabTasks),
      (Icons.calendar_month_outlined, Icons.calendar_month, l10n.tabCalendar),
      (
        Icons.account_balance_wallet_outlined,
        Icons.account_balance_wallet,
        l10n.tabMoney,
      ),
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
                  // Inset from the bar's top edge, so the tab reads as its
                  // own box whatever the page shows above the bar.
                  top: 4,
                  height: _barHeight - 8,
                  left: width * shell.currentIndex + 2,
                  width: width - 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.background,
                      borderRadius: BorderRadius.circular(SelaRadii.block),
                    ),
                  ),
                ),
                NavigationBar(
                  selectedIndex: shell.currentIndex,
                  onDestinationSelected: (i) {
                    if (i != shell.currentIndex) {
                      shell
                          .route
                          .branches[shell.currentIndex]
                          .navigatorKey
                          .currentState
                          ?.popUntil((route) => route is PageRoute);
                      Haptics.select();
                    }
                    shell.goBranch(
                      i,
                      initialLocation: i == 0 || i == shell.currentIndex,
                    );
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
