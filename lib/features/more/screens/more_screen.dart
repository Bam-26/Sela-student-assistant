import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';

/// "More" tab: entry points to secondary features.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = [
      (Icons.sticky_note_2_outlined, l10n.moreNotes, AppRoutes.notes),
      (Icons.rule_outlined, l10n.moreRules, AppRoutes.rules),
      (Icons.view_week_outlined, l10n.moreTimetable, AppRoutes.timetable),
      (Icons.settings_outlined, l10n.moreSettings, AppRoutes.settings),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabMore)),
      body: ListView(
        padding: const EdgeInsets.all(SelaSpacing.lg),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (icon, label, route) in entries)
                  ListTile(
                    leading: Icon(icon),
                    title: Text(label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(route),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
