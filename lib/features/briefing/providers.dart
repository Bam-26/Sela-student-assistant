import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/router.dart';
import '../../domain/engines/briefing_composer.dart';
import '../../domain/engines/reminder_planner.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/planned_notification.dart';
import '../today/providers.dart';

/// Every logged expense (newest first).
final expensesProvider = StreamProvider<List<Expense>>(
  (ref) => ref.watch(expenseRepositoryProvider).watchAll(),
);

/// Sela's briefing writer in [languageCode] (`en` / `id`), over the current
/// schedule, items and expenses. Loading until all are loaded.
final briefingComposerProvider =
    Provider.family<AsyncValue<BriefingComposer>, String>((ref, languageCode) {
      final source = ref.watch(scheduleSourceProvider);
      final expenses = ref.watch(expensesProvider);
      if (expenses.hasError && !expenses.hasValue) {
        return AsyncValue.error(expenses.error!, expenses.stackTrace!);
      }
      return source.whenData(
        (s) => BriefingComposer(
          engine: s.engine,
          items: s.items,
          expenses: expenses.value ?? const [],
          currency: s.settings.currency,
          name: s.settings.name,
          languageCode: languageCode,
        ),
      );
    });

/// Language of texts written outside widgets (notifications): English, like
/// the app itself.
String notificationLanguage(AppSettings settings) => 'en';

/// Settings + composer in the notification language.
final _plannerInputsProvider =
    Provider<AsyncValue<(AppSettings, BriefingComposer)>>((ref) {
      final settings = ref.watch(settingsProvider);
      final s = settings.value;
      if (s == null) return const AsyncValue.loading();
      return ref
          .watch(briefingComposerProvider(notificationLanguage(s)))
          .whenData((composer) => (s, composer));
    });

/// Keeps scheduled notifications in sync with the data (SPEC F9): plans
/// right away on app start, again [debounce] after any repository or
/// settings change, and on [replanNow] (app resume). State = number of
/// plans applied (handy for tests).
final reminderSyncProvider = NotifierProvider<ReminderSync, int>(
  ReminderSync.new,
);

class ReminderSync extends Notifier<int> {
  static const debounce = Duration(seconds: 2);

  Timer? _timer;
  bool _started = false;
  Future<void> _queue = Future<void>.value();

  void _requestReplan() {
    unawaited(
      replanNow().catchError((Object error, StackTrace stack) {
        debugPrint('Notification replanning failed');
      }),
    );
  }

  @override
  int build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(_plannerInputsProvider, (_, next) {
      if (!next.hasValue) return;
      if (_started) {
        _timer?.cancel();
        _timer = Timer(debounce, _requestReplan);
      } else {
        _started = true;
        scheduleMicrotask(_requestReplan);
      }
    }, fireImmediately: true);
    return 0;
  }

  /// Cancels everything and schedules the next [planDays] days.
  Future<void> replanNow() {
    _timer?.cancel();
    final next = _queue.then((_) => _applyLatest());
    // A failed run must release the queue for the next request.
    _queue = next.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return next;
  }

  Future<void> _applyLatest() async {
    if (!ref.mounted) return;
    final (settings, composer) = switch (ref.read(_plannerInputsProvider)) {
      AsyncData(:final value) => value,
      _ => (null, null),
    };
    if (settings == null || composer == null) return;
    final plan = settings.onboardingDone
        ? planNotifications(
            now: ref.read(clockProvider).now(),
            settings: settings,
            composer: composer,
          )
        : const <PlannedNotification>[];
    await ref.read(notificationSchedulerProvider).apply(plan);
    if (ref.mounted) state++;
  }
}

/// Whether notifications are allowed (Settings shows it). Invalidate after
/// asking, and on resume (the user may change it in system settings).
final notificationPermissionProvider = FutureProvider<bool>(
  (ref) => ref.watch(notificationSchedulerProvider).isPermissionGranted(),
);

/// True while a "Close the day" sheet should open (a notification tap);
/// Today opens it and clears the flag.
final closeDayRequestProvider = NotifierProvider<CloseDayRequest, bool>(
  CloseDayRequest.new,
);

class CloseDayRequest extends Notifier<bool> {
  @override
  bool build() => false;

  void request() => state = true;
  void clear() => state = false;
}

/// Handles a tapped notification [payload]: Today, plus the "Close the
/// day" sheet for the evening summary.
void openNotification(Ref ref, String payload) {
  ref.read(routerProvider).go(AppRoutes.today);
  if (payload == NotificationPayload.closeDay) {
    ref.read(closeDayRequestProvider.notifier).request();
  }
}

/// Listens for notification taps (and the one that launched the app) for
/// as long as it is watched (by the app widget).
final notificationTapsProvider = Provider<void>((ref) {
  final scheduler = ref.watch(notificationSchedulerProvider);
  final sub = scheduler.taps.listen((p) => openNotification(ref, p));
  ref.onDispose(sub.cancel);
  unawaited(
    scheduler.launchPayload().then((p) {
      if (p != null && ref.mounted) openNotification(ref, p);
    }),
  );
});
