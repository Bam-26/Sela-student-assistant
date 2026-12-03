import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/ai_http.dart';
import '../data/services/cloud_transcriber.dart';
import '../data/services/cloud_voice_input.dart';
import '../data/services/phone_voice_input.dart';
import '../data/services/record_audio_recorder.dart';
import '../domain/entities/ai_engine.dart';
import '../domain/services/ai_outcome.dart';
import '../domain/services/audio_recorder.dart';
import '../domain/services/voice_input.dart';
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

  Future<bool> remove(String slot) async {
    if (!await ref.read(aiKeyStoreProvider).delete(slot)) return false;
    state = AsyncData({...?state.value}..remove(slot));
    return true;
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

/// The phone's own speech recognizer. Tests override it with a fake.
final phoneVoiceProvider = Provider<VoiceInput>((ref) => PhoneVoiceInput());

/// Records clips for a cloud voice engine. Tests override it with a fake.
final audioRecorderProvider = Provider<AudioRecorderService>(
  (ref) => RecordAudioRecorder(),
);

/// Uploads a clip / reads account usage. Tests override both (no network).
final aiUploadProvider = Provider<AiUpload>(
  (ref) => ioAiUpload(AiConfig.voiceTimeout),
);
final aiGetProvider = Provider<AiGet>((ref) => ioAiGet(AiConfig.timeout));

/// The last problem of the user's voice AI. While there is one, Sela
/// listens with the phone instead.
class VoiceStatus {
  const VoiceStatus({this.problem, this.until, this.creditsPerSecond});

  final AiOutcome? problem;

  /// When a "could not reach it" problem ends (null = until the key or
  /// engine changes, or the app restarts).
  final DateTime? until;

  /// What one second of speech cost on ElevenLabs, measured from the
  /// account's own numbers (null until one clip has been measured).
  final double? creditsPerSecond;
}

class VoiceStatusNotifier extends Notifier<VoiceStatus> {
  @override
  VoiceStatus build() => const VoiceStatus();

  void record(AiOutcome outcome, Duration clip) {
    final rate = state.creditsPerSecond;
    switch (outcome) {
      case AiOutcome.ok:
        state = VoiceStatus(creditsPerSecond: rate);
        unawaited(_measure(clip));
      case AiOutcome.invalidKey || AiOutcome.usedUp:
        state = VoiceStatus(problem: outcome, creditsPerSecond: rate);
      case AiOutcome.failed:
        state = VoiceStatus(
          problem: outcome,
          until: ref.read(clockProvider).now().add(AiConfig.voiceRetryAfter),
          creditsPerSecond: rate,
        );
    }
  }

  /// Reads the quota again and learns what the clip cost.
  Future<void> _measure(Duration clip) async {
    final before = ref.read(voiceQuotaProvider).value;
    ref.invalidate(voiceQuotaProvider);
    final after = await ref.read(voiceQuotaProvider.future);
    if (before == null || after == null || clip.inSeconds < 2) return;
    final spent = after.used - before.used;
    if (spent <= 0) return;
    state = VoiceStatus(
      problem: state.problem,
      until: state.until,
      creditsPerSecond: spent / clip.inSeconds,
    );
  }

  /// Drops a "could not reach it" problem whose time is over.
  void expire() {
    final until = state.until;
    if (until != null && !ref.read(clockProvider).now().isBefore(until)) {
      state = VoiceStatus(creditsPerSecond: state.creditsPerSecond);
    }
  }

  /// The key or engine changed: try the cloud engine again.
  void clear() => state = VoiceStatus(creditsPerSecond: state.creditsPerSecond);
}

final voiceStatusProvider = NotifierProvider<VoiceStatusNotifier, VoiceStatus>(
  VoiceStatusNotifier.new,
);

/// Speech to text for the input bar: the user's voice AI when one is set
/// up and working, otherwise the phone's recognizer.
final voiceInputProvider = Provider<VoiceInput>((ref) {
  final phone = ref.watch(phoneVoiceProvider);
  final choice = ref.watch(settingsProvider.select((s) => s.value?.voiceAi));
  if (choice == null) return phone;
  final keys = ref.watch(aiKeySlotsProvider).value ?? const <String>{};
  final ready = voiceEngineStatus(choice, keys) == EngineStatus.ready;
  if (!ready || ref.watch(voiceStatusProvider).problem != null) return phone;
  return CloudVoiceInput(
    recorder: ref.watch(audioRecorderProvider),
    transcriber: CloudTranscriber(
      choice: choice,
      keys: ref.watch(aiKeyStoreProvider),
      upload: ref.watch(aiUploadProvider),
      postJson: ref.watch(aiTransportProvider),
    ),
    onReport: ref.read(voiceStatusProvider.notifier).record,
  );
});

/// ElevenLabs account usage this period.
class VoiceQuota {
  const VoiceQuota({required this.used, required this.limit, this.resetAt});

  final int used;
  final int limit;
  final DateTime? resetAt;

  int get left => limit > used ? limit - used : 0;
}

/// The ElevenLabs quota of the user's key, or null (another engine, no
/// key, offline, or a key without permission to read it).
final voiceQuotaProvider = FutureProvider<VoiceQuota?>((ref) async {
  final choice = ref.watch(settingsProvider.select((s) => s.value?.voiceAi));
  if (choice?.provider != VoiceAiProvider.elevenLabs) return null;
  ref.watch(aiKeySlotsProvider);
  try {
    final key = await ref.watch(aiKeyStoreProvider).read('elevenlabs');
    if (key == null) return null;
    final response = await ref.watch(aiGetProvider)(
      Uri.parse('${AiConfig.elevenLabsBase}/user/subscription'),
      {'xi-api-key': key},
    );
    if (response.status != 200) return null;
    final json = jsonDecode(response.body);
    if (json is! Map) return null;
    final used = json['character_count'];
    final limit = json['character_limit'];
    final reset = json['next_character_count_reset_unix'];
    if (used is! num || limit is! num) return null;
    return VoiceQuota(
      used: used.toInt(),
      limit: limit.toInt(),
      resetAt: reset is num
          ? DateTime.fromMillisecondsSinceEpoch(reset.toInt() * 1000)
          : null,
    );
  } on Object {
    return null;
  }
});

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
