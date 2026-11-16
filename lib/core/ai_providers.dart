import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/ai_http.dart';
import '../domain/entities/ai_engine.dart';
import '../domain/services/ai_outcome.dart';
import 'ai_config.dart';
import 'providers.dart';

/// Every key slot Sela knows about.
final allKeySlots = {
  for (final p in TextAiProvider.values) textKeySlot(p),
  for (final p in VoiceAiProvider.values) voiceKeySlot(p),
};

/// Which key slots hold a key. Only presence is kept in memory here; the
/// keys themselves are read from the store when a request needs them.
class AiKeySlots extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final store = ref.watch(aiKeyStoreProvider);
    final present = <String>{};
    for (final slot in allKeySlots) {
      if (await store.read(slot) != null) present.add(slot);
    }
    return present;
  }

  /// Saves [key] for [slot] (empty = remove). False when it was not saved.
  Future<bool> save(String slot, String key) async {
    final ok = await ref.read(aiKeyStoreProvider).write(slot, key);
    if (ok) {
      final next = {...?state.value};
      key.trim().isEmpty ? next.remove(slot) : next.add(slot);
      state = AsyncData(next);
    }
    return ok;
  }

  Future<void> remove(String slot) async {
    await ref.read(aiKeyStoreProvider).delete(slot);
    state = AsyncData({...?state.value}..remove(slot));
  }
}

final aiKeySlotsProvider = AsyncNotifierProvider<AiKeySlots, Set<String>>(
  AiKeySlots.new,
);

/// Status of the chosen text AI, for Settings.
EngineStatus textEngineStatus(
  EngineChoice<TextAiProvider>? choice,
  Set<String> keys,
) => engineStatusOf(
  chosen: choice != null,
  custom: choice?.provider == TextAiProvider.custom,
  hasKey: choice != null && keys.contains(textKeySlot(choice.provider)),
  baseUrl: choice?.baseUrl,
);

/// Status of the chosen voice AI, for Settings.
EngineStatus voiceEngineStatus(
  EngineChoice<VoiceAiProvider>? choice,
  Set<String> keys,
) => engineStatusOf(
  chosen: choice != null,
  custom: choice?.provider == VoiceAiProvider.custom,
  hasKey: choice != null && keys.contains(voiceKeySlot(choice.provider)),
  baseUrl: choice?.baseUrl,
);

/// Sends the AI requests. Tests override it with a fake (no network).
final aiTransportProvider = Provider<AiTransport>(
  (ref) => ioAiTransport(AiConfig.timeout),
);

/// Sela's own count of text AI requests today, and the last problem.
/// Kept in memory: it starts again when the app restarts.
class AiUsage {
  const AiUsage({this.day, this.requests = 0, this.tokens = 0, this.problem});

  /// `yyyy-m-d` the counts belong to.
  final String? day;
  final int requests;
  final int tokens;

  /// [AiOutcome.invalidKey] or [AiOutcome.usedUp] until a request works
  /// again or the key changes.
  final AiOutcome? problem;
}

class AiUsageNotifier extends Notifier<AiUsage> {
  @override
  AiUsage build() => const AiUsage();

  void record(AiCallReport report) {
    final now = ref.read(clockProvider).now();
    final day = '${now.year}-${now.month}-${now.day}';
    final same = state.day == day;
    final sent = report.outcome != AiOutcome.invalidKey;
    state = AiUsage(
      day: day,
      requests: (same ? state.requests : 0) + (sent ? 1 : 0),
      tokens: (same ? state.tokens : 0) + report.tokens,
      problem: switch (report.outcome) {
        AiOutcome.ok => null,
        AiOutcome.invalidKey || AiOutcome.usedUp => report.outcome,
        AiOutcome.failed => state.problem,
      },
    );
  }

  /// The key or engine changed: forget the old problem.
  void clearProblem() => state = AiUsage(
    day: state.day,
    requests: state.requests,
    tokens: state.tokens,
  );
}

final aiUsageProvider = NotifierProvider<AiUsageNotifier, AiUsage>(
  AiUsageNotifier.new,
);
