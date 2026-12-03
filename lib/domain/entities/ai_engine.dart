import 'package:equatable/equatable.dart';

import 'ai_endpoint.dart';

/// Who reads lines Sela's own parser is unsure about (with the user's key).
enum TextAiProvider { gemini, openai, claude, openRouter, custom }

/// Who turns speech into text (with the user's key). No choice = the
/// phone's own speech recognizer.
enum VoiceAiProvider { elevenLabs, openai, groq, geminiAudio, custom }

/// The chosen provider plus, for "custom", where it lives and which model.
/// Keys are never part of this (they live in the secure key store).
class EngineChoice<P extends Enum> extends Equatable {
  const EngineChoice(this.provider, {this.baseUrl, this.model});

  final P provider;
  final String? baseUrl;
  final String? model;

  Map<String, Object?> toJson() => {
    'provider': provider.name,
    if (baseUrl != null) 'baseUrl': baseUrl,
    if (model != null) 'model': model,
  };

  /// Null for missing or unknown data (e.g. a provider from a newer app).
  static EngineChoice<P>? fromJson<P extends Enum>(
    Object? json,
    List<P> values,
  ) {
    if (json is! Map) return null;
    final name = json['provider'];
    final provider = values.where((v) => v.name == name).firstOrNull;
    if (provider == null) return null;
    return EngineChoice<P>(
      provider,
      baseUrl: json['baseUrl'] as String?,
      model: json['model'] as String?,
    );
  }

  @override
  List<Object?> get props => [provider, baseUrl, model];
}

/// Key store slot of a text provider. One slot per vendor, so OpenAI and
/// Gemini keys serve both text and voice.
String textKeySlot(TextAiProvider p) => switch (p) {
  TextAiProvider.gemini => 'gemini',
  TextAiProvider.openai => 'openai',
  TextAiProvider.claude => 'claude',
  TextAiProvider.openRouter => 'openrouter',
  TextAiProvider.custom => 'custom-text',
};

/// Key store slot of a voice provider (see [textKeySlot]).
String voiceKeySlot(VoiceAiProvider p) => switch (p) {
  VoiceAiProvider.elevenLabs => 'elevenlabs',
  VoiceAiProvider.openai => 'openai',
  VoiceAiProvider.groq => 'groq',
  VoiceAiProvider.geminiAudio => 'gemini',
  VoiceAiProvider.custom => 'custom-voice',
};

/// How an engine looks in Settings.
enum EngineStatus {
  /// Nothing chosen: Sela alone / phone speech.
  off,

  /// Chosen, but its key (or custom address) is missing.
  needsKey,

  /// Chosen and set up.
  ready,
}

/// [EngineStatus] of a choice. A custom engine may run without a key (a
/// local server), but it needs an address.
EngineStatus engineStatusOf({
  required bool chosen,
  required bool custom,
  required bool hasKey,
  required String? baseUrl,
  bool allowLocalHttp = allowDevelopmentAiHttp,
}) {
  if (!chosen) return EngineStatus.off;
  if (custom) {
    final uri = Uri.tryParse((baseUrl ?? '').trim());
    return uri == null ||
            !validAiEndpoint(
              uri,
              hasKey: hasKey,
              allowLocalHttp: allowLocalHttp,
            )
        ? EngineStatus.needsKey
        : EngineStatus.ready;
  }
  return hasKey ? EngineStatus.ready : EngineStatus.needsKey;
}
