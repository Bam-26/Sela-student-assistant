import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/app.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/entities/planned_notification.dart';
import 'package:sela/features/briefing/providers.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

class BlockingNotifications extends FakeNotificationScheduler {
  final gate = Completer<void>();
  int active = 0;
  int maxActive = 0;
  int calls = 0;
  bool failNext = false;

  @override
  Future<void> apply(List<PlannedNotification> plan) async {
    active++;
    maxActive = active > maxActive ? active : maxActive;
    calls++;
    try {
      if (calls == 1) await gate.future;
      if (failNext) {
        failNext = false;
        throw StateError('Injected scheduling failure');
      }
      await super.apply(plan);
    } finally {
      active--;
    }
  }
}

void main() {
  testWidgets(
    'replans serialize, read latest settings and recover after failure',
    (tester) async {
      final scheduler = BlockingNotifications();
      await pumpSelaApp(tester, notifications: scheduler);
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SelaApp)),
      );
      final sync = container.read(reminderSyncProvider.notifier);
      expect(scheduler.calls, 1);
      final queued = sync.replanNow();
      await container
          .read(settingsProvider.notifier)
          .edit((settings) => settings.copyWith(onboardingDone: false));
      scheduler.gate.complete();
      await queued;
      expect(scheduler.maxActive, 1);
      expect(scheduler.current, isEmpty);

      scheduler.failNext = true;
      await expectLater(sync.replanNow(), throwsStateError);
      final before = container.read(reminderSyncProvider);
      await sync.replanNow();
      expect(container.read(reminderSyncProvider), before + 1);
      expect(scheduler.active, 0);
    },
  );
}
