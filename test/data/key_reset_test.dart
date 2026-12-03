import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/ai_providers.dart';
import 'package:sela/core/providers.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/fake_services.dart';
import '../helpers/sample_data.dart';

class _RefusedKeys extends FakeAiKeyStore {
  @override
  Future<bool> delete(String slot) async => false;
  @override
  Future<bool> clear() async => false;
}

void main() {
  ProviderContainer container(FakeData data, FakeAiKeyStore keys) {
    final result = ProviderContainer(
      overrides: [
        ...data.overrides,
        aiKeyStoreProvider.overrideWithValue(keys),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 11, 17))),
      ],
    );
    addTearDown(result.dispose);
    return result;
  }

  test('failed key deletion does not pretend the saved key is gone', () async {
    final keys = _RefusedKeys()..keys['gemini'] = 'fake';
    final scope = container(FakeData(), keys);
    await scope.read(aiKeySlotsProvider.future);
    expect(
      await scope.read(aiKeySlotsProvider.notifier).remove('gemini'),
      isFalse,
    );
    expect(scope.read(aiKeySlotsProvider).value, contains('gemini'));
    expect(keys.keys, contains('gemini'));
  });
  test('reset clears secure keys and planning data', () async {
    final data = FakeData();
    await data.items.save(Sample.task());
    final keys = FakeAiKeyStore()..keys['openai'] = 'fake';
    final scope = container(data, keys);
    await scope.read(backupServiceProvider).resetAll();
    expect(keys.keys, isEmpty);
    expect(await data.items.getAll(), isEmpty);
  });
  test('failed key cleanup leaves planning data intact for retry', () async {
    final data = FakeData();
    final original = Sample.task();
    await data.items.save(original);
    final keys = _RefusedKeys()..keys['openai'] = 'fake';
    final scope = container(data, keys);
    await expectLater(
      scope.read(backupServiceProvider).resetAll(),
      throwsStateError,
    );
    expect(await data.items.getAll(), [original]);
    expect(keys.keys, isNotEmpty);
  });
}
