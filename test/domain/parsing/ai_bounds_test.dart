import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/ai_endpoint.dart';
import 'package:sela/domain/parsing/parse_result.dart';

void main() {
  test('untrusted AI numbers cannot overflow times or money', () {
    final result = ParseResult.fromJson(const {
      'title': 'x',
      'start': 999999,
      'end': -1,
      'amountMinor': -200,
      'estimateMinutes': 1000000,
      'confidence': double.infinity,
    });
    expect(result.start, isNull);
    expect(result.end, isNull);
    expect(result.amountMinor, isNull);
    expect(result.estimateMinutes, isNull);
    expect(result.confidence.isFinite, isTrue);
    expect(ParseResult.fromJson(const {'start': '24:00'}).start, isNull);
    expect(ParseResult.fromJson(const {'end': '24:00'}).end, 1440);
  });
  test('remote AI needs HTTPS; credential-bearing URLs and public HTTP are rejected', () {
    expect(
      validAiEndpoint(Uri.parse('http://192.168.1.5/v1'), hasKey: true),
      isFalse,
    );
    expect(
      validAiEndpoint(Uri.parse('http://localhost:8080/v1'), hasKey: true),
      isTrue,
    );
    for (final url in [
      'https://api.example/v1',
      'http://localhost:8080/v1',
      'http://192.168.1.5/v1',
    ]) {
      expect(validAiEndpoint(Uri.parse(url)), isTrue, reason: url);
    }
    for (final url in [
      'http://public.example/v1',
      'https://user:secret@api.example/v1',
      'https://api.example/v1?key=secret',
      'file:///tmp/x',
      'https://api.example/v1#secret',
    ]) {
      expect(validAiEndpoint(Uri.parse(url)), isFalse, reason: url);
    }
  });
}
