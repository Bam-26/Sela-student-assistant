import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Bounds both allocation and total read time for untrusted responses.
Future<String> readHttpText(
  HttpClientResponse response,
  Duration timeout, {
  int maxBytes = 2 * 1024 * 1024,
}) async {
  Future<String> read() async {
    if (response.contentLength > maxBytes) {
      throw const HttpException('Response too large');
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(timeout)) {
      if (bytes.length + chunk.length > maxBytes) {
        throw const HttpException('Response too large');
      }
      bytes.add(chunk);
    }
    return utf8.decode(bytes.takeBytes());
  }

  return read().timeout(timeout);
}
