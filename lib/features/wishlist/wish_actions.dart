import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/haptics.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/widgets/sela_snack_bar.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/parsing/wish_link.dart';
import '../items/providers.dart';
import '../items/widgets/item_feedback.dart';
import 'providers.dart';
import 'widgets/wish_plan_sheet.dart';

void _say(ScaffoldMessengerState messenger, SnackBar bar) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(bar);

/// Completes a purchase and offers an atomic Undo.
Future<void> runBought(BuildContext context, WidgetRef ref, Item item) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(wishPurchaseActionsProvider);
  try {
    final purchase = await actions.buy(item);
    if (purchase == null || !messenger.mounted) return;
    Haptics.success();
    _say(
      messenger,
      selaSnackBar(
        content: Text(l10n.wishMarkedBought),
        action: SnackBarAction(
          label: l10n.actionUndo,
          onPressed: () async {
            try {
              if (!await actions.undo(purchase) && messenger.mounted) {
                _say(
                  messenger,
                  selaSnackBar(content: Text(l10n.itemUndoFailed)),
                );
              }
            } on Object {
              if (messenger.mounted) {
                _say(
                  messenger,
                  selaSnackBar(content: Text(l10n.itemSaveFailed)),
                );
              }
            }
          },
        ),
      ),
    );
  } on Object {
    if (messenger.mounted) {
      _say(messenger, selaSnackBar(content: Text(l10n.itemSaveFailed)));
    }
  }
}

/// Converts the wish only after the plan sheet is confirmed.
Future<void> runPlan(BuildContext context, WidgetRef ref, Item item) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(itemActionsProvider);
  final now = ref.read(clockProvider).now();
  final plan = await showWishPlanSheet(context, title: item.title, now: now);
  if (plan == null || !context.mounted) return;
  final (:date, :start) = plan;
  final dateText = Fmt.date(context, date);
  final change = start == null
      ? await actions.promoteToTask(item, date)
      : await actions.promoteToEvent(item, date, start);
  if (!messenger.mounted) return;
  if (change != null) Haptics.success();
  showItemChange(
    messenger,
    actions,
    change,
    l10n,
    start == null
        ? l10n.somedayPromoted(dateText)
        : l10n.wishPlanned(dateText, MinutesOfDay.format(start)),
  );
}

/// Opens [url] in the browser, or says so when that fails.
Future<void> openWishLink(BuildContext context, String url) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    final normalized = normalizeWishLink(url);
    if (normalized != null) {
      opened = await launchUrl(
        Uri.parse(normalized),
        mode: LaunchMode.externalApplication,
      );
    }
  } on Exception {
    opened = false;
  }
  if (!opened) {
    _say(messenger, selaSnackBar(content: Text(l10n.wishLinkOpenFailed)));
  }
}

/// Swipe left: delete, with Undo.
Future<void> deleteWish(BuildContext context, WidgetRef ref, Item item) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(itemActionsProvider);
  await actions.delete(item);
  _say(
    messenger,
    selaSnackBar(
      content: Text(l10n.wishDeleted),
      action: SnackBarAction(
        label: l10n.actionUndo,
        onPressed: () => actions.restore(item),
      ),
    ),
  );
}
