import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/placeholder_screen.dart';

/// Placeholder until the Someday feature is built.
class SomedayScreen extends StatelessWidget {
  const SomedayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScreen(
      title: l10n.tabSomeday,
      message: l10n.emptySomeday,
    );
  }
}
