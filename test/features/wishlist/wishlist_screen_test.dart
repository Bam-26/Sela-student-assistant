import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Finder navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('add an activity, then plan it as a task', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await tester.tap(navLabel('Wishlist'));
    await settle(tester);
    expect(find.textContaining('park them here'), findsOneWidget);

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
    // Date picker opens on tomorrow (Tue 20 Oct 2026).
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(find.text('No set time'));
    await settle(tester);

    final task = (await data.items.getById(idea.id))!;
    expect(task.type, ItemType.task);
    expect(task.wishKind, isNull);
    expect(task.dueAt, DateTime(2026, 10, 20, 23, 59));
    expect(find.text('Learn Docker'), findsNothing);
    expect(find.textContaining('Now a task for'), findsOneWidget);
    expect(find.textContaining('park them here'), findsOneWidget);
  });

  testWidgets('system back in the plan time picker changes nothing', (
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
    await tester.tap(navLabel('Wishlist'));
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('wishAction-cafe')));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.text('No set time'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(find.text('No set time'), findsNothing);
    final same = (await data.items.getById('cafe'))!;
    expect(same.type, ItemType.someday);
    expect(same.wishKind, WishKind.activity);
    expect(same.dueAt, isNull);
  });

  testWidgets('a link that cannot open shows a snackbar', (tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      Item(
        id: 'cafe',
        type: ItemType.someday,
        title: 'Try café Y',
        wishKind: WishKind.activity,
        link: 'https://example.com/menu',
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 1),
      ),
    );
    await pumpSelaApp(tester, data: data);
    await tester.tap(navLabel('Wishlist'));
    await settle(tester);
    expect(find.text('example.com'), findsOneWidget);

    // No url_launcher plugin in widget tests, so launching throws.
    await tester.tap(find.byKey(const ValueKey('wishLink-cafe')));
    await settle(tester);
    expect(find.textContaining("Couldn't open"), findsOneWidget);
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
    await tester.tap(navLabel('Wishlist'));
    await settle(tester);
    expect(find.text('Try café Y'), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('wish-cafe')),
      const Offset(-600, 0),
    );
    await settle(tester);
    expect(await data.items.getAll(), isEmpty);
    expect(find.text('Try café Y'), findsNothing);
  });
}
