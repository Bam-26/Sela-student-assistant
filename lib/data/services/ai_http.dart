import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../../domain/entities/ai_endpoint.dart';
import '../../domain/services/ai_outcome.dart';
import 'bounded_http.dart';

/// Status and body of one HTTP answer.
class AiHttpResponse {
  const AiHttpResponse(this.status, this.body);

  final int status;
  final String body;
}

/// Sends a JSON POST. Throws on network errors and timeouts. Tests pass a
/// fake, so nothing here touches the network in tests.
typedef AiTransport = Future<AiHttpResponse> Function(
  Uri uri,
  Map<String, String> headers,
  Map<String, Object?> body,
);

/// Sends one audio clip as `multipart/form-data` (field `file`, plus
/// [fields]). Throws on network errors and timeouts.
typedef AiUpload = Future<AiHttpResponse> Function(
  Uri uri,
  Map<String, String> headers,
  Map<String, String> fields,
  Uint8List wav,
);

/// A plain GET (account usage). Throws on network errors and timeouts.
typedef AiGet = Future<AiHttpResponse> Function(
  Uri uri,
  Map<String, String> headers,
);

Future<AiHttpResponse> _read(HttpClientResponse response, Duration t) async =>
    AiHttpResponse(response.statusCode, await readHttpText(response, t));

/// [AiTransport] over `dart:io`. Never logs headers or bodies (they carry
/// the user's key and text).
bool _validRequest(Uri uri, Map<String, String> headers, bool allowLocalHttp) =>
    validAiEndpoint(
      uri,
      allowLocalHttp: allowLocalHttp,
      hasKey: headers.keys.any(
        (name) => {
          'authorization',
          'x-api-key',
          'xi-api-key',
          'x-goog-api-key',
        }.contains(name.toLowerCase()),
      ),
    );

AiTransport ioAiTransport(
  Duration timeout, {
  HttpClient? client,
  bool allowLocalHttp = allowDevelopmentAiHttp,
}) {
  final http = client ?? HttpClient();
  http.connectionTimeout = timeout;
  return (uri, headers, body) async {
    if (!_validRequest(uri, headers, allowLocalHttp)) {
      throw const HttpException('Unsafe AI endpoint');
    }
    final bytes = utf8.encode(jsonEncode(body));
    if (bytes.length > 2 * 1024 * 1024) {
      throw const HttpException('Request too large');
    }
    final request = await http.postUrl(uri).timeout(timeout);
    try {
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      headers.forEach(request.headers.set);
      request.add(bytes);
      return await _read(await request.close().timeout(timeout), timeout);
    } on Object {
      request.abort();
      rethrow;
    }
  };
}

/// [AiUpload] over `dart:io`.
AiUpload ioAiUpload(
  Duration timeout, {
  HttpClient? client,
  bool allowLocalHttp = allowDevelopmentAiHttp,
}) {
  final http = client ?? HttpClient();
  http.connectionTimeout = timeout;
  return (uri, headers, fields, wav) async {
    if (!_validRequest(uri, headers, allowLocalHttp)) {
      throw const HttpException('Unsafe AI endpoint');
    }
    if (wav.length > 2 * 1024 * 1024 ||
        fields.entries.any(
          (entry) =>
              !RegExp(r'^[a-z_]+$').hasMatch(entry.key) ||
              entry.value.length > 400 ||
              entry.value.contains(RegExp(r'[\r\n]')),
        )) {
      throw const HttpException('Invalid audio request');
    }
    final random = Random.secure();
    final boundary =
        '----sela-${base64UrlEncode(List.generate(18, (_) => random.nextInt(256)))}';
    final body = BytesBuilder();
    void line(String s) => body.add(utf8.encode('$s\r\n'));
    fields.forEach((name, value) {
      line('--$boundary');
      line('Content-Disposition: form-data; name="$name"');
      line('');
      line(value);
    });
    line('--$boundary');
    line('Content-Disposition: form-data; name="file"; filename="voice.wav"');
    line('Content-Type: audio/wav');
    line('');
    body.add(wav);
    line('');
    line('--$boundary--');
    final request = await http.postUrl(uri).timeout(timeout);
    try {
      request.followRedirects = false;
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'multipart/form-data; boundary=$boundary',
      );
      headers.forEach(request.headers.set);
      request.add(body.takeBytes());
      return await _read(await request.close().timeout(timeout), timeout);
    } on Object {
      request.abort();
      rethrow;
    }
  };
}

/// [AiGet] over `dart:io`.
AiGet ioAiGet(
  Duration timeout, {
  HttpClient? client,
  bool allowLocalHttp = allowDevelopmentAiHttp,
}) {
  final http = client ?? HttpClient();
  http.connectionTimeout = timeout;
  return (uri, headers) async {
    if (!_validRequest(uri, headers, allowLocalHttp)) {
      throw const HttpException('Unsafe AI endpoint');
    }
    final request = await http.getUrl(uri).timeout(timeout);
    try {
      request.followRedirects = false;
      headers.forEach(request.headers.set);
      return await _read(await request.close().timeout(timeout), timeout);
    } on Object {
      request.abort();
      rethrow;
    }
  };
}

/// Why a provider's answer failed, or null for 200. Quota markers are read
/// first: ElevenLabs answers 401 for both a bad key and a used-up quota.
AiOutcome? aiProblemOf(AiHttpResponse r) {
  if (r.status == 200) return null;
  final body = r.body.toLowerCase();
  if (r.status == 429 ||
      r.status == 402 ||
      body.contains('quota_exceeded') ||
      body.contains('insufficient_quota') ||
      body.contains('credit balance')) {
    return AiOutcome.usedUp;
  }
  if (r.status == 401 ||
      r.status == 403 ||
      body.contains('api_key_invalid') ||
      body.contains('api key not valid')) {
    return AiOutcome.invalidKey;
  }
  return AiOutcome.failed;
}
