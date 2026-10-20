import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../haptics.dart';
import '../l10n/app_localizations.dart';

/// Scaffold with Sela's bottom navigation around the active tab.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: NavigationBar(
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
      ),
    );
  }
}
