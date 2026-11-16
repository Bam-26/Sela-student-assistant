import 'dart:convert';

import '../../core/ai_config.dart';
import '../../domain/entities/ai_engine.dart';
import '../../domain/parsing/ai_prompt.dart';
import '../../domain/parsing/parse_context.dart';
import '../../domain/parsing/parse_result.dart';
import '../../domain/services/ai_key_store.dart';
import '../../domain/services/ai_outcome.dart';
import '../../domain/services/ai_service.dart';
import 'ai_http.dart';

/// The user's own text AI (bring your own key): Gemini, OpenAI-style chat
/// (OpenAI, OpenRouter, custom) or Claude, over plain HTTPS. Any failure
/// gives null, so the local parse is kept. Keys go only into the request
/// headers of the chosen provider.
class ByokTextAi implements AiService {
  ByokTextAi({
    required this.choice,
    required this.keys,
    required this.transport,
    this.ready = true,
    this.onReport,
  });

  final EngineChoice<TextAiProvider> choice;
  final AiKeyStore keys;
  final AiTransport transport;

  /// Whether the choice is fully set up (key present / address given).
  final bool ready;

  /// Told how each request ended (Settings shows it).
  final void Function(AiCallReport report)? onReport;

  @override
  bool get isAvailable => ready;

  @override
  Future<ParseResult?> parse(String text, ParseContext ctx) async {
    final (report, result) = await _ask(text, ctx);
    onReport?.call(report);
    return result;
  }

  /// One small request to check the key and address (Settings → Test).
  Future<AiOutcome> test(ParseContext ctx) async =>
      (await _ask('lunch tomorrow 12:30', ctx)).$1.outcome;

  Future<(AiCallReport, ParseResult?)> _ask(
    String text,
    ParseContext ctx,
  ) async {
    const failed = (AiCallReport(AiOutcome.failed), null);
    try {
      final key = await keys.read(textKeySlot(choice.provider));
      final custom = choice.provider == TextAiProvider.custom;
      if (key == null && !custom) {
        return (const AiCallReport(AiOutcome.invalidKey), null);
      }
      final prompt = '${parsePrompt(text, ctx)}\n$parseFieldsHint';
      final request = _request(prompt, key);
      if (request == null) return failed;
      final response = await transport(
        request.uri,
        request.headers,
        request.body,
      );
      final problem = _problem(response);
      if (problem != null) return (AiCallReport(problem), null);
      final json = jsonDecode(response.body);
      if (json is! Map) return failed;
      final tokens = request.tokens(json);
      final answer = request.text(json);
      final raw = answer == null ? null : firstJsonObject(answer);
      final parsed = raw == null ? null : jsonDecode(raw);
      if (parsed is! Map<String, Object?>) {
        return (AiCallReport(AiOutcome.failed, tokens: tokens), null);
      }
      return (
        AiCallReport(AiOutcome.ok, tokens: tokens),
        ParseResult.fromJson(parsed),
      );
    } on Object {
      return failed;
    }
  }

  _Request? _request(String prompt, String? key) {
    final model = (choice.model ?? '').trim();
    switch (choice.provider) {
      case TextAiProvider.gemini:
        final m = model.isEmpty ? AiConfig.model : model;
        return _Request(
          Uri.parse('${AiConfig.geminiBase}/models/$m:generateContent'),
          {'x-goog-api-key': key!},
          {
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                ],
              },
            ],
            'generationConfig': {
              'temperature': 0.1,
              'responseMimeType': 'application/json',
            },
          },
          text: (j) => _at(j, ['candidates', 0, 'content', 'parts', 0, 'text']),
          tokens: (j) => _int(_at(j, ['usageMetadata', 'totalTokenCount'])),
        );
      case TextAiProvider.claude:
        return _Request(
          Uri.parse('${AiConfig.claudeBase}/messages'),
          {'x-api-key': key!, 'anthropic-version': AiConfig.claudeVersion},
          {
            'model': model.isEmpty ? AiConfig.claudeModel : model,
            'max_tokens': 2000,
            'output_config': {'effort': 'low'},
            'messages': [
              {'role': 'user', 'content': prompt},
            ],
          },
          // Thinking blocks may come first: take the text blocks. A refusal
          // has no usable text, so the local parse is kept.
          text: (j) {
            if (j['stop_reason'] == 'refusal') return null;
            final content = j['content'];
            if (content is! List) return null;
            return [
              for (final block in content)
                if (block is Map && block['type'] == 'text') block['text'],
            ].whereType<String>().join();
          },
          tokens: (j) =>
              _int(_at(j, ['usage', 'input_tokens'])) +
              _int(_at(j, ['usage', 'output_tokens'])),
        );
      case TextAiProvider.openai:
      case TextAiProvider.openRouter:
      case TextAiProvider.custom:
        final base = switch (choice.provider) {
          TextAiProvider.openai => AiConfig.openAiBase,
          TextAiProvider.openRouter => AiConfig.openRouterBase,
          _ => (choice.baseUrl ?? '').trim(),
        };
        final m = model.isNotEmpty
            ? model
            : switch (choice.provider) {
                TextAiProvider.openai => AiConfig.openAiModel,
                TextAiProvider.openRouter => AiConfig.openRouterModel,
                _ => '',
              };
        if (base.isEmpty || m.isEmpty) return null;
        final root = base.endsWith('/')
            ? base.substring(0, base.length - 1)
            : base;
        return _Request(
          Uri.parse('$root/chat/completions'),
          {if (key != null) 'Authorization': 'Bearer $key'},
          {
            'model': m,
            'messages': [
              {'role': 'user', 'content': prompt},
            ],
          },
          text: (j) => _at(j, ['choices', 0, 'message', 'content']),
          tokens: (j) => _int(_at(j, ['usage', 'total_tokens'])),
        );
    }
  }

  /// Why a non-200 answer failed, or null for 200.
  static AiOutcome? _problem(AiHttpResponse r) {
    if (r.status == 200) return null;
    final body = r.body.toLowerCase();
    if (r.status == 401 ||
        r.status == 403 ||
        body.contains('api_key_invalid') ||
        body.contains('api key not valid')) {
      return AiOutcome.invalidKey;
    }
    if (r.status == 429 ||
        r.status == 402 ||
        body.contains('insufficient_quota') ||
        body.contains('credit balance')) {
      return AiOutcome.usedUp;
    }
    return AiOutcome.failed;
  }
}

class _Request {
  const _Request(
    this.uri,
    this.headers,
    this.body, {
    required this.text,
    required this.tokens,
  });

  final Uri uri;
  final Map<String, String> headers;
  final Map<String, Object?> body;

  /// The model's answer text in a provider reply.
  final String? Function(Map<Object?, Object?> json) text;

  /// Tokens the provider reports for the request.
  final int Function(Map<Object?, Object?> json) tokens;
}

/// `json[step][step]…` when it has type [T], else null.
T? _at<T>(Object? json, List<Object> path) {
  Object? at = json;
  for (final step in path) {
    if (step is int) {
      if (at is! List || at.length <= step) return null;
      at = at[step];
    } else {
      if (at is! Map) return null;
      at = at[step];
    }
  }
  return at is T ? at : null;
}

int _int(Object? v) => v is num ? v.toInt() : 0;
