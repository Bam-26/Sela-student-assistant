import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/features/input/providers.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';

void main() {
  test('note and wishlist prefixes are recognised as entries', () {
    for (final text in [
      'note: ubah format laporan',
      '  catatan ubah format laporan',
      'ide: pindah kos',
      'Catat batal beli buku',
      'wishlist kerjain ulang meja',
    ]) {
      expect(LocalParser.isNoteOrWishEntry(text), isTrue, reason: text);
    }
    for (final text in [
      'tugas laporan diubah jam 9',
      'ide bagus ubah format laporan',
      'notebook baru',
    ]) {
      expect(LocalParser.isNoteOrWishEntry(text), isFalse, reason: text);
    }
  });

  testWidgets('a note whose text says "ubah" is saved as a note', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 3, 10);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    // A task the change command could otherwise have targeted.
    final task = Item(
      id: 'laporan',
      type: ItemType.task,
      title: 'format laporan',
      dueAt: DateTime(2026, 12, 5, 23, 59),
      createdAt: now,
      updatedAt: now,
    );
    await data.items.save(task);
    await pumpSelaApp(tester, data: data, clock: FakeClock(now));
    final input = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('smartInputField'))),
    ).read(smartInputProvider);

    for (final text in [
      'note: ubah format laporan',
      'catatan: batal rapat, pindah ke zoom',
      'note: kerjakan bab 2 dulu',
    ]) {
      final r = await input.parseLocal(text);
      expect(r.type, ParseType.note, reason: text);
      expect(r.changeExisting, isFalse, reason: text);
      expect(r.cancelExisting, isFalse, reason: text);
      expect(r.scheduleWork, isFalse, reason: text);
    }

    final r = await input.parse('note: ubah format laporan');
    expect(r.type, ParseType.note);
    expect(r.title, 'ubah format laporan');
    final outcome = await input.save(r);
    expect(outcome, isA<ItemOutcome>());
    expect((outcome as ItemOutcome).item.type, ItemType.note);
    expect(await data.items.getById('laporan'), task);
  });

  testWidgets('a change command without a note prefix still works', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 3, 10);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      Item(
        id: 'laporan',
        type: ItemType.task,
        title: 'laporan',
        dueAt: DateTime(2026, 12, 5, 23, 59),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await pumpSelaApp(tester, data: data, clock: FakeClock(now));
    final input = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('smartInputField'))),
    ).read(smartInputProvider);

    final r = await input.parseLocal('tugas laporan diundur jumat');
    expect(r.changeExisting, isTrue);
  });
}
