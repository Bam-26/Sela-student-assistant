import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Replaces the url_launcher plugin. Without it the launch goes to a real
/// platform channel, whose reply never arrives during `tester.pump`.
class _FakeLauncher extends UrlLauncherPlatform {
  _FakeLauncher(this._launch);

  final Future<bool> Function() _launch;
  String? url;
  PreferredLaunchMode? mode;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) {
    this.url = url;
    mode = options.mode;
    return _launch();
  }
}

void main() {
  testWidgets('wishlist search stays local and combines with kind filters', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    final now = DateTime(2026, 12, 2);
    for (final item in [
      Item(
        id: 'keyboard',
        type: ItemType.someday,
        title: 'Keyboard',
        wishKind: WishKind.thing,
        priceMinor: 35000,
        priceCurrency: 'MYR',
        createdAt: now,
        updatedAt: now,
      ),
      Item(
        id: 'cafe',
        type: ItemType.someday,
        title: 'Cafe Y',
        wishKind: WishKind.activity,
        createdAt: now,
        updatedAt: now,
      ),
      Item(
        id: 'task',
        type: ItemType.task,
        title: 'Keyboard task',
        createdAt: now,
        updatedAt: now,
      ),
    ]) {
      await data.items.save(item);
    }
    final original = await data.items.getAll();
    await pumpSelaApp(tester, data: data);
    await openSecondaryPage(tester, 'Wishlist');
    await settle(tester);
    expect(find.byIcon(Icons.star_border), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);
    final search = find.byKey(const ValueKey('wishSearch'));
    await tester.enterText(search, '  KEY  ');
    await tester.pump();
    expect(find.byKey(const ValueKey('wish-keyboard')), findsOneWidget);
    expect(find.byKey(const ValueKey('wish-cafe')), findsNothing);
    expect(find.text('Keyboard task'), findsNothing);
    await tester.tap(find.text('Activities'));
    await tester.pump();
    expect(find.byKey(const ValueKey('wishSearchEmpty')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wishSearchClear')));
    await tester.pump();
    expect(find.byKey(const ValueKey('wish-cafe')), findsOneWidget);
    expect(find.byKey(const ValueKey('wish-keyboard')), findsNothing);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(find.byKey(const ValueKey('wish-keyboard')), findsOneWidget);
    expect(await data.items.getAll(), original);
    expect(tester.takeException(), isNull);
  });

  for (final price in <int?>[null, 8500]) {
    testWidgets(
      'Bought removes a wish immediately and Undo reverses price $price',
      (tester) async {
        final data = FakeData(
          settings: const AppSettings(onboardingDone: true),
        );
        final now = DateTime(2026, 12, 1);
        final wish = Item(
          id: 'keyboard',
          type: ItemType.someday,
          title: 'Keyboard',
          wishKind: WishKind.thing,
          priceMinor: price,
          priceCurrency: 'MYR',
          createdAt: now,
          updatedAt: now,
        );
        await data.items.save(wish);
        await pumpSelaApp(tester, data: data);
        await openSecondaryPage(tester, 'Wishlist');
        await settle(tester);
        await tester.tap(find.byKey(const ValueKey('wishAction-keyboard')));
        await settle(tester);
        expect(await data.items.getById('keyboard'), isNull);
        expect(await data.expenses.getAll(), hasLength(price == null ? 0 : 1));
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byKey(const ValueKey('wishBought')), findsNothing);
        await tester.tap(find.text('Undo'));
        await settle(tester);
        expect(await data.items.getById('keyboard'), wish);
        expect(await data.expenses.getAll(), isEmpty);
      },
    );
  }
  testWidgets('add an activity, then plan it as a task', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await openSecondaryPage(tester, 'Wishlist');
    await settle(tester);
    expect(find.textContaining('Keep them all here'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('wishAdd')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('wishTitle')),
      'Learn Docker',
    );
    await tester.tap(find.byKey(const ValueKey('estimate-60')));
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await settle(tester);

    final idea = (await data.items.getAll()).single;
    expect(idea.type, ItemType.someday);
    expect(idea.wishKind, WishKind.activity);
    expect(idea.estimateMinutes, 60);
    expect(idea.dueAt, isNull);
    expect(find.text('Learn Docker'), findsOneWidget);
    expect(find.text('1h'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('wishAction-${idea.id}')));
    await settle(tester);
    expect(find.byKey(const ValueKey('wishPlanSheet')), findsOneWidget);
    expect(find.byKey(const ValueKey('datePickerConfirm')), findsNothing);
    expect(find.byKey(const ValueKey('selaTimePicker')), findsNothing);
    expect(find.text('No set time'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wishPlanDate')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('datePickerDay-2026-10-21')));
    await tester.tap(find.byKey(const ValueKey('datePickerConfirm')));
    await settle(tester);
    expect(find.byKey(const ValueKey('selaTimePicker')), findsNothing);
    expect(await data.items.getById(idea.id), idea);
    await tester.tap(find.byKey(const ValueKey('wishPlanSave')));
    await settle(tester);

    final task = (await data.items.getById(idea.id))!;
    expect(task.type, ItemType.task);
    expect(task.wishKind, isNull);
    expect(task.dueAt, DateTime(2026, 10, 21, 23, 59));
    expect(find.text('Learn Docker'), findsNothing);
    expect(find.textContaining('Now a task for'), findsOneWidget);
    expect(find.textContaining('Keep them all here'), findsOneWidget);
  });

  testWidgets('time picker back preserves the draft and Cancel discards it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      Item(
        id: 'cafe',
        type: ItemType.someday,
        title: 'Try café Y',
        wishKind: WishKind.activity,
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 1),
      ),
    );
    await pumpSelaApp(tester, data: data);
    await openSecondaryPage(tester, 'Wishlist');
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('wishAction-cafe')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('wishPlanTime')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('timeConfirm')));
    await settle(tester);
    final sheet = find.byKey(const ValueKey('wishPlanSheet'));
    final time = find.descendant(of: sheet, matching: find.text('10:00'));
    expect(time, findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('wishPlanTime')));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(time, findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('wishPlanCancel')));
    await settle(tester);
    expect(sheet, findsNothing);
    final same = (await data.items.getById('cafe'))!;
    expect(same.type, ItemType.someday);
    expect(same.wishKind, WishKind.activity);
    expect(same.dueAt, isNull);
  });

  testWidgets('Save Plan with a time creates an event', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final data = FakeData(
      settings: const AppSettings(
        onboardingDone: true,
        themeMode: AppThemeMode.dark,
      ),
    );
    final wish = Item(
      id: 'art',
      type: ItemType.someday,
      title: 'Visit the art market',
      wishKind: WishKind.activity,
      location: 'Central Hall',
      estimateMinutes: 90,
      createdAt: DateTime(2026, 10, 1),
      updatedAt: DateTime(2026, 10, 1),
    );
    await data.items.save(wish);
    await pumpSelaApp(tester, data: data);
    await openSecondaryPage(tester, 'Wishlist');
    await settle(tester);

    final planAction = find.byKey(const ValueKey('wishAction-art'));
    await tester.ensureVisible(planAction);
    await settle(tester);
    await tester.tap(planAction);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('wishPlanTime')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('timeConfirm')));
    await settle(tester);
    expect(await data.items.getById(wish.id), wish);

    await tester.tap(find.byKey(const ValueKey('wishPlanSave')));
    await settle(tester);
    final event = (await data.items.getById(wish.id))!;
    expect(event.type, ItemType.event);
    expect(event.location, wish.location);
    expect(event.dueAt, isNull);
    expect(event.startAt, DateTime(2026, 10, 20, 10));
    expect(event.endAt, DateTime(2026, 10, 20, 11, 30));
    expect(tester.takeException(), isNull);
  });

  group('opening a link', () {
    Future<_FakeLauncher> tapLink(
      WidgetTester tester,
      Future<bool> Function() launch, {
      String link = 'https://example.com/menu',
    }) async {
      final original = UrlLauncherPlatform.instance;
      addTearDown(() => UrlLauncherPlatform.instance = original);
      final launcher = _FakeLauncher(launch);
      UrlLauncherPlatform.instance = launcher;
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await data.items.save(
        Item(
          id: 'cafe',
          type: ItemType.someday,
          title: 'Try café Y',
          wishKind: WishKind.activity,
          link: link,
          createdAt: DateTime(2026, 10, 1),
          updatedAt: DateTime(2026, 10, 1),
        ),
      );
      await pumpSelaApp(tester, data: data);
      await openSecondaryPage(tester, 'Wishlist');
      await settle(tester);

      await tester.tap(find.byKey(const ValueKey('wishLink-cafe')));
      await settle(tester);
      return launcher;
    }

    testWidgets('opens in the browser, with no snackbar', (tester) async {
      final launcher = await tapLink(tester, () async => true);
      expect(launcher.url, 'https://example.com/menu');
      expect(launcher.mode, PreferredLaunchMode.externalApplication);
      expect(find.textContaining("Couldn't open"), findsNothing);
    });

    testWidgets(
      'unsafe links already stored by an older import never reach the launcher',
      (tester) async {
        final launcher = await tapLink(
          tester,
          () async => true,
          link: 'intent://untrusted/#Intent;scheme=app;end',
        );
        expect(launcher.url, isNull);
        expect(find.textContaining("Couldn't open"), findsOneWidget);
      },
    );

    testWidgets('shows a snackbar when the launch returns false', (
      tester,
    ) async {
      await tapLink(tester, () async => false);
      expect(find.textContaining("Couldn't open"), findsOneWidget);
    });

    testWidgets('shows a snackbar when the launch throws', (tester) async {
      await tapLink(tester, () async => throw PlatformException(code: 'nope'));
      expect(find.textContaining("Couldn't open"), findsOneWidget);
    });
  });

  testWidgets('swipe left deletes a wish', (tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      Item(
        id: 'cafe',
        type: ItemType.someday,
        title: 'Try café Y',
        wishKind: WishKind.activity,
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 1),
      ),
    );
    await pumpSelaApp(tester, data: data);
    await openSecondaryPage(tester, 'Wishlist');
    await settle(tester);
    expect(find.text('Try café Y'), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('wish-cafe')),
      const Offset(-600, 0),
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('wishDeleteConfirm')));
    await settle(tester);
    expect(await data.items.getAll(), isEmpty);
    expect(find.text('Try café Y'), findsNothing);
  });
}
