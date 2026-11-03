import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/haptics.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/widgets/pickers.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/time_types.dart';
import '../items/providers.dart';
import '../money/widgets/expense_editor_sheet.dart';

enum _BoughtChoice { logExpense, justMark }

void _say(ScaffoldMessengerState messenger, SnackBar bar) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(bar);

/// "Bought": offers to log an expense with the price (a prefilled sheet the
/// user confirms). It is marked bought only after that sheet is saved, or
/// when the user chooses not to log it.
Future<void> runBought(BuildContext context, WidgetRef ref, Item item) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(itemActionsProvider);
  final price = item.priceMinor;
  final currency =
      item.priceCurrency ?? ref.read(settingsProvider).value?.currency ?? 'MYR';
  final choice = await showDialog<_BoughtChoice>(
    context: context,
    builder: (context) => AlertDialog(
      key: const ValueKey('wishBoughtDialog'),
      title: Text(l10n.wishBoughtTitle(item.title)),
      content: Text(
        price == null
            ? l10n.wishBoughtBody
            : l10n.wishBoughtBodyPrice(Fmt.money(context, price, currency)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: const ValueKey('wishJustMark'),
          onPressed: () => Navigator.pop(context, _BoughtChoice.justMark),
          child: Text(l10n.wishJustMark),
        ),
        FilledButton(
          key: const ValueKey('wishLogExpense'),
          onPressed: () => Navigator.pop(context, _BoughtChoice.logExpense),
          child: Text(l10n.wishLogExpense),
        ),
      ],
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == _BoughtChoice.logExpense) {
    final logged = await showExpenseEditor(
      context,
      prefillAmountMinor: price,
      prefillCurrency: currency,
      prefillNote: item.title,
      prefillCategory: ExpenseCategory.shopping,
    );
    if (!logged) return;
  }
  await actions.setBought(item, bought: true);
  _say(messenger, SnackBar(content: Text(l10n.wishMarkedBought)));
}

/// "Plan it": pick a date, then a time. With a time it becomes an event;
/// "No set time" makes it a task due that day. Cancelling the date or going
/// back from the time picker changes nothing.
Future<void> runPlan(BuildContext context, WidgetRef ref, Item item) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(itemActionsProvider);
  final now = ref.read(clockProvider).now();
  final today = LocalDate.fromDateTime(now);
  final picked = await showDatePicker(
    context: context,
    helpText: l10n.somedayPromoteHelp,
    initialDate: today.addDays(1).toDateTime(),
    firstDate: today.toDateTime(),
    lastDate: today.addDays(365 * 2).toDateTime(),
  );
  if (picked == null || !context.mounted) return;
  final date = LocalDate.fromDateTime(picked);
  final dateText = Fmt.date(context, date);
  final answer = await askTimeOrSkip(
    context,
    now.hour >= 23 ? 23 * 60 : (now.hour + 1) * 60,
    helpText: l10n.wishPlanTimeHelp,
    skipText: l10n.wishNoTime,
  );
  if (answer == null) return;
  final start = answer.minutes;
  if (start == null) {
    await actions.promoteToTask(item, date);
  } else {
    await actions.promoteToEvent(item, date, start);
  }
  Haptics.success();
  _say(
    messenger,
    SnackBar(
      content: Text(
        start == null
            ? l10n.somedayPromoted(dateText)
            : l10n.wishPlanned(dateText, MinutesOfDay.format(start)),
      ),
    ),
  );
}

/// Opens [url] in the browser, or says so when that fails.
Future<void> openWishLink(BuildContext context, String url) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } on Exception {
    opened = false;
  }
  if (!opened) {
    _say(messenger, SnackBar(content: Text(l10n.wishLinkOpenFailed)));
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
    SnackBar(
      content: Text(l10n.wishDeleted),
      action: SnackBarAction(
        label: l10n.actionUndo,
        onPressed: () => actions.restore(item),
      ),
    ),
  );
}
