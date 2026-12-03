import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/router.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';

/// "More" tab: entry points to secondary features, one ticket each.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final entries = [
      (Icons.inbox_outlined, l10n.inboxTitle, AppRoutes.inbox, null),
      (Icons.search, l10n.searchTitle, AppRoutes.search, null),
      (Icons.sticky_note_2_outlined, l10n.moreNotes, AppRoutes.notes, 2),
      (Icons.rule_outlined, l10n.moreRules, AppRoutes.rules, 5),
      (Icons.view_week_outlined, l10n.moreTimetable, AppRoutes.timetable, 0),
      (Icons.settings_outlined, l10n.moreSettings, AppRoutes.settings, null),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabMore)),
      body: ListView(
        padding: const EdgeInsets.all(SelaSpacing.md),
        children: [
          for (final (icon, label, route, colorIndex) in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
              child: _Entry(
                icon: icon,
                label: label,
                color: colorIndex == null
                    ? t.chrome
                    : CoursePalette.colorAt(colorIndex),
                onTap: () => context.push(route),
              ),
            ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Semantics(
      button: true,
      child: Ticket(
        fill: t.surface,
        stubColor: color,
        stubWidth: 56,
        onTap: onTap,
        stub: Icon(icon, color: CoursePalette.onColor(color)),
        body: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: SelaType.display(20, color: t.ink, tracking: 0.6),
              ),
            ),
            Icon(Icons.chevron_right, color: t.inkMuted),
          ],
        ),
      ),
    );
  }
}
