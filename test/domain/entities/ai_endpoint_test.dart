import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/ai_catalog.dart';
import 'package:sela/domain/entities/ai_endpoint.dart';
import 'package:sela/domain/entities/ai_engine.dart';

void main() {
  const local = [
    'http://localhost:8080/v1',
    'http://127.0.0.1/v1',
    'http://[::1]:8080/v1',
    'http://192.168.1.2/v1',
    'http://10.0.0.2/v1',
    'http://172.16.0.2/v1',
  ];

  test('domain build policy matches Flutter debug mode', () {
    expect(allowDevelopmentAiHttp, kDebugMode);
  });

  test(
    'HTTPS-only policy rejects every local HTTP address with or without a key',
    () {
      for (final address in local) {
        for (final hasKey in [false, true]) {
          expect(
            validAiEndpoint(
              Uri.parse(address),
              hasKey: hasKey,
              allowLocalHttp: false,
            ),
            isFalse,
            reason: address,
          );
        }
      }
      expect(
        validAiEndpoint(
          Uri.parse('https://api.example/v1'),
          hasKey: true,
          allowLocalHttp: false,
        ),
        isTrue,
      );
    },
  );

  test(
    'a local HTTP opt-in cannot bypass release/profile build restrictions',
    () {
      for (final address in local) {
        expect(
          validAiEndpoint(Uri.parse(address), allowLocalHttp: true),
          kDebugMode,
          reason: address,
        );
      }
      expect(
        validAiEndpoint(Uri.parse('http://localhost:8080/v1'), hasKey: true),
        kDebugMode,
      );
      expect(
        validAiEndpoint(
          Uri.parse('http://192.168.1.2/v1'),
          hasKey: true,
          allowLocalHttp: true,
        ),
        isFalse,
      );
      expect(
        validAiEndpoint(
          Uri.parse('http://public.example/v1'),
          allowLocalHttp: true,
        ),
        isFalse,
      );
    },
  );

  test(
    'stored custom HTTP engines are unavailable under the HTTPS-only policy',
    () {
      expect(
        engineStatusOf(
          chosen: true,
          custom: true,
          hasKey: true,
          baseUrl: 'http://localhost:8080/v1',
          allowLocalHttp: false,
        ),
        EngineStatus.needsKey,
      );
      expect(
        engineStatusOf(
          chosen: true,
          custom: true,
          hasKey: false,
          baseUrl: 'https://api.example/v1',
          allowLocalHttp: false,
        ),
        EngineStatus.ready,
      );
    },
  );

  test('LocalAI HTTP presets appear only in debug builds', () {
    for (final presets in [AiCatalog.textPresets, AiCatalog.voicePresets]) {
      expect(presets.any((p) => p.baseUrl.startsWith('http:')), kDebugMode);
    }
  });
}
