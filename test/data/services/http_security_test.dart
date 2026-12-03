import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/ai_http.dart';
import 'package:sela/data/services/bounded_http.dart';

class _Headers implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.body, {this.statusCode = 200, this.contentLength = -1});
  final Stream<List<int>> body;
  @override
  final int statusCode;
  @override
  final int contentLength;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => body.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Request implements HttpClientRequest {
  _Request(this.response);
  final HttpClientResponse response;
  @override
  bool followRedirects = true;
  @override
  final HttpHeaders headers = _Headers();
  final bytes = <int>[];
  bool aborted = false;
  @override
  void add(List<int> data) => bytes.addAll(data);
  @override
  Future<HttpClientResponse> close() async => response;
  @override
  void abort([Object? exception, StackTrace? stackTrace]) {
    aborted = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Client implements HttpClient {
  _Client(this.request);
  final _Request request;
  int opens = 0;
  @override
  Duration? connectionTimeout;
  @override
  Future<HttpClientRequest> postUrl(Uri url) async {
    opens++;
    return request;
  }

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    opens++;
    return request;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  const timeout = Duration(seconds: 1);
  final uri = Uri.parse('https://api.example/v1/test');
  for (final kind in ['get', 'post', 'upload']) {
    Future<AiHttpResponse> send(
      _Client client,
      Uri address,
      Map<String, String> headers,
    ) => switch (kind) {
      'get' => ioAiGet(timeout, client: client, allowLocalHttp: false)(
        address,
        headers,
      ),
      'post' => ioAiTransport(timeout, client: client, allowLocalHttp: false)(
        address,
        headers,
        {'text': 'private draft'},
      ),
      _ => ioAiUpload(timeout, client: client, allowLocalHttp: false)(
        address,
        headers,
        {'model': 'whisper'},
        Uint8List(4),
      ),
    };

    test(
      '$kind HTTPS-only policy blocks HTTP before connecting or sending data',
      () async {
        for (final address in [
          'http://localhost:8080/v1',
          'http://127.0.0.1/v1',
          'http://[::1]/v1',
          'http://192.168.1.2/v1',
          'http://public.example/v1',
        ]) {
          for (final headers in <Map<String, String>>[
            {},
            {'Authorization': 'Bearer fake'},
          ]) {
            final request = _Request(_Response(const Stream.empty()));
            final client = _Client(request);
            await expectLater(
              send(client, Uri.parse(address), headers),
              throwsA(isA<HttpException>()),
            );
            expect(client.opens, 0);
            expect(request.bytes, isEmpty);
          }
        }
      },
    );

    test('$kind HTTPS works under the HTTPS-only policy', () async {
      final client = _Client(
        _Request(_Response(Stream.value(utf8.encode('{}')))),
      );
      expect(
        (await send(client, uri, {'Authorization': 'Bearer fake'})).status,
        200,
      );
      expect(client.opens, 1);
      expect(client.request.followRedirects, isFalse);
    });

    test('$kind does not follow credential redirects', () async {
      final request = _Request(
        _Response(Stream.value(utf8.encode('{}')), statusCode: 302),
      );
      final client = _Client(request);
      final AiHttpResponse response;
      if (kind == 'get') {
        response = await ioAiGet(timeout, client: client)(uri, {
          'xi-api-key': 'fake',
        });
      } else if (kind == 'post') {
        response = await ioAiTransport(timeout, client: client)(uri, {
          'x-goog-api-key': 'fake',
        }, {});
      } else {
        response = await ioAiUpload(timeout, client: client)(
          uri,
          {'Authorization': 'Bearer fake'},
          {'model': 'whisper'},
          Uint8List(4),
        );
      }
      expect(response.status, 302);
      expect(request.followRedirects, isFalse);
      expect(client.opens, 1);
      expect(client.connectionTimeout, timeout);
    });
  }
  test(
    'oversized content/chunked responses and stalled reads fail safely',
    () async {
      await expectLater(
        readHttpText(
          _Response(Stream.value([1]), contentLength: 11),
          timeout,
          maxBytes: 10,
        ),
        throwsA(isA<HttpException>()),
      );
      await expectLater(
        readHttpText(
          _Response(
            Stream.fromIterable([
              [1, 2, 3],
              [4, 5, 6],
            ]),
          ),
          timeout,
          maxBytes: 5,
        ),
        throwsA(isA<HttpException>()),
      );
      final stalled = StreamController<List<int>>();
      await expectLater(
        readHttpText(
          _Response(stalled.stream),
          const Duration(milliseconds: 10),
        ),
        throwsA(isA<TimeoutException>()),
      );
      unawaited(stalled.close());
    },
  );
  test(
    'HTTP keys to a LAN peer are rejected before opening a connection',
    () async {
      for (final header in [
        'Authorization',
        'x-api-key',
        'xi-api-key',
        'X-Goog-Api-Key',
      ]) {
        final client = _Client(_Request(_Response(const Stream.empty())));
        await expectLater(
          ioAiGet(timeout, client: client)(Uri.parse('http://192.168.1.2/v1'), {
            header: 'fake',
          }),
          throwsA(isA<HttpException>()),
        );
        expect(client.opens, 0);
      }
    },
  );
  test('oversized response aborts the originating request', () async {
    final request = _Request(
      _Response(const Stream.empty(), contentLength: 3 * 1024 * 1024),
    );
    await expectLater(
      ioAiGet(timeout, client: _Client(request))(uri, {}),
      throwsA(isA<HttpException>()),
    );
    expect(request.aborted, isTrue);
  });
  test(
    'multipart field injection is rejected before opening a connection',
    () async {
      final client = _Client(_Request(_Response(const Stream.empty())));
      await expectLater(
        ioAiUpload(timeout, client: client)(uri, {}, {
          'model': 'x\r\nInjected: y',
        }, Uint8List(1)),
        throwsA(isA<HttpException>()),
      );
      expect(client.opens, 0);
    },
  );
}
