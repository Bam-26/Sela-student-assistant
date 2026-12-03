import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../router.dart';

/// Explicit escape to Today, independent of the secondary-page history.
class TodayButton extends StatelessWidget {
  const TodayButton({super.key, this.onPressed});
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
    key: const ValueKey('goToday'),
    tooltip: AppLocalizations.of(context).tabToday,
    icon: const Icon(Icons.home_outlined),
    onPressed: onPressed ?? () => context.go(AppRoutes.today),
  );
}
