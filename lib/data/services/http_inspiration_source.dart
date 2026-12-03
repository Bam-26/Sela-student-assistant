import 'dart:convert';
import 'dart:io';

import '../../core/inspiration_config.dart';
import '../../domain/entities/ai_endpoint.dart';
import '../../domain/entities/daily_inspiration.dart';
import '../../domain/services/inspiration_service.dart';
import 'bounded_http.dart';

/// ZenQuotes for quotes, Sela's Vercel function for NLT verses. Any failure
/// (offline, timeout, bad data) gives an empty result.
class HttpInspirationSource implements InspirationSource {
  HttpInspirationSource({HttpClient? client})
    : _client = client ?? HttpClient() {
    _client.connectionTimeout = InspirationConfig.timeout;
  }

  final HttpClient _client;

  @override
  Future<List<QuoteEntry>> fetchQuotes() async {
    final json = await _getJson(Uri.parse(InspirationConfig.quotesUrl));
    return json is List ? parseZenQuotes(json) : const [];
  }

  @override
  Future<String?> fetchVerse(String apiReference) async {
    const base = InspirationConfig.verseProxyUrl;
    if (base.isEmpty) return null;
    final endpoint = Uri.tryParse(base);
    if (endpoint == null || !validAiEndpoint(endpoint)) return null;
    final uri = endpoint.replace(queryParameters: {'ref': apiReference});
    final json = await _getJson(uri);
    if (json is! Map) return null;
    final text = json['text'];
    return text is String && text.trim().isNotEmpty ? text.trim() : null;
  }

  Future<Object?> _getJson(Uri uri) async {
    HttpClientRequest? request;
    try {
      request = await _client.getUrl(uri).timeout(InspirationConfig.timeout);
      request.followRedirects = false;
      final response = await request.close().timeout(InspirationConfig.timeout);
      if (response.statusCode != HttpStatus.ok) {
        request.abort();
        return null;
      }
      final body = await readHttpText(response, InspirationConfig.timeout);
      return jsonDecode(body);
    } on Object {
      request?.abort();
      return null;
    }
  }
}

/// Reads ZenQuotes' `[{"q": …, "a": …}]`. Its rate-limit notice comes in the
/// same shape, signed `zenquotes.io`, and is dropped with anything too long.
List<QuoteEntry> parseZenQuotes(List<Object?> json) => [
  for (final e in json.whereType<Map<Object?, Object?>>())
    if (e['q'] case final String q
        when q.trim().isNotEmpty &&
            q.length <= InspirationConfig.maxQuoteLength &&
            e['a'] != 'zenquotes.io')
      QuoteEntry(q.trim(), (e['a'] as String? ?? '').trim()),
];
