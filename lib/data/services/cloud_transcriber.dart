import 'dart:convert';
import 'dart:typed_data';

import '../../core/ai_config.dart';
import '../../domain/entities/ai_engine.dart';
import '../../domain/services/ai_key_store.dart';
import '../../domain/services/ai_outcome.dart';
import 'ai_http.dart';

/// Turns one recorded clip into text with the user's own voice AI:
/// ElevenLabs Scribe, OpenAI-style transcription (OpenAI, Groq, custom) or
/// Gemini audio. Never throws; the key goes only into request headers.
class CloudTranscriber {
  const CloudTranscriber({
    required this.choice,
    required this.keys,
    required this.upload,
    required this.postJson,
  });

  final EngineChoice<VoiceAiProvider> choice;
  final AiKeyStore keys;
  final AiUpload upload;
  final AiTransport postJson;

  /// The transcript of [wav], or why there is none. [localeId] like `id_ID`
  /// hints the language (null = detect).
  Future<(AiOutcome, String?)> transcribe(
    Uint8List wav, {
    String? localeId,
  }) async {
    const failed = (AiOutcome.failed, null);
    try {
      final provider = choice.provider;
      final key = await keys.read(voiceKeySlot(provider));
      if (key == null && provider != VoiceAiProvider.custom) {
        return (AiOutcome.invalidKey, null);
      }
      final language = localeId?.split('_').first;
      final model = (choice.model ?? '').trim();
      final AiHttpResponse response;
      final List<Object> path;
      switch (provider) {
        case VoiceAiProvider.elevenLabs:
          response = await upload(
            Uri.parse('${AiConfig.elevenLabsBase}/speech-to-text'),
            {'xi-api-key': key!},
            {
              'model_id': model.isEmpty ? AiConfig.elevenLabsModel : model,
              'language_code': ?language,
            },
            wav,
          );
          path = ['text'];
        case VoiceAiProvider.geminiAudio:
          final m = model.isEmpty ? AiConfig.model : model;
          response = await postJson(
            Uri.parse('${AiConfig.geminiBase}/models/$m:generateContent'),
            {'x-goog-api-key': key!},
            {
              'contents': [
                {
                  'parts': [
                    {
                      'text':
                          'Write down exactly what is said in this audio. '
                          'Reply with the words only, no notes.',
                    },
                    {
                      'inline_data': {
                        'mime_type': 'audio/wav',
                        'data': base64Encode(wav),
                      },
                    },
                  ],
                },
              ],
              'generationConfig': {'temperature': 0},
            },
          );
          path = ['candidates', 0, 'content', 'parts', 0, 'text'];
        case VoiceAiProvider.openai:
        case VoiceAiProvider.groq:
        case VoiceAiProvider.custom:
          final base = switch (provider) {
            VoiceAiProvider.openai => AiConfig.openAiBase,
            VoiceAiProvider.groq => AiConfig.groqBase,
            _ => (choice.baseUrl ?? '').trim(),
          };
          final m = model.isNotEmpty
              ? model
              : switch (provider) {
                  VoiceAiProvider.openai => AiConfig.openAiVoiceModel,
                  VoiceAiProvider.groq => AiConfig.groqVoiceModel,
                  _ => '',
                };
          if (base.isEmpty || m.isEmpty) return failed;
          final root = base.endsWith('/')
              ? base.substring(0, base.length - 1)
              : base;
          response = await upload(
            Uri.parse('$root/audio/transcriptions'),
            {'Authorization': ?(key == null ? null : 'Bearer $key')},
            {'model': m, 'language': ?language},
            wav,
          );
          path = ['text'];
      }
      final problem = aiProblemOf(response);
      if (problem != null) return (problem, null);
      Object? at = jsonDecode(response.body);
      for (final step in path) {
        at = switch (step) {
          final int i when at is List && at.length > i => at[i],
          final String k when at is Map => at[k],
          _ => null,
        };
      }
      final text = at is String ? at.trim() : '';
      return text.isEmpty ? failed : (AiOutcome.ok, text);
    } on Object {
      return failed;
    }
  }
}
