import 'dart:convert';
import 'dart:io';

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

/// [AiTransport] over `dart:io`. Never logs headers or bodies (they carry
/// the user's key and text).
AiTransport ioAiTransport(Duration timeout, {HttpClient? client}) {
  final http = client ?? HttpClient();
  return (uri, headers, body) async {
    final request = await http.postUrl(uri).timeout(timeout);
    request.headers.contentType = ContentType.json;
    headers.forEach(request.headers.set);
    request.add(utf8.encode(jsonEncode(body)));
    final response = await request.close().timeout(timeout);
    final text = await response.transform(utf8.decoder).join().timeout(timeout);
    return AiHttpResponse(response.statusCode, text);
  };
}
