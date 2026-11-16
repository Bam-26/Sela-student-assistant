import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/repositories/drift_inspiration_store.dart';
import '../../data/services/http_inspiration_source.dart';
import '../../domain/engines/daily_inspiration_engine.dart';
import '../../domain/entities/daily_inspiration.dart';
import '../../domain/services/inspiration_service.dart';

/// Tests override this with a fake, so they never touch the network.
final inspirationSourceProvider = Provider<InspirationSource>(
  (ref) => HttpInspirationSource(),
);

final inspirationStoreProvider = Provider<InspirationStore>(
  (ref) => DriftInspirationStore(ref.watch(databaseProvider)),
);

final inspirationEngineProvider = Provider<DailyInspirationEngine>(
  (ref) => DailyInspirationEngine(
    source: ref.watch(inspirationSourceProvider),
    store: ref.watch(inspirationStoreProvider),
  ),
);

/// Today's line. Asks again only when the date or the choice changes.
final todayInspirationProvider = FutureProvider<DailyInspiration?>((ref) async {
  final date = ref.watch(todayProvider);
  final mode = ref.watch(settingsProvider.select((s) => s.value?.inspiration));
  if (mode == null) return null;
  final engine = ref.watch(inspirationEngineProvider);
  final picked = await engine.today(date, mode);
  unawaited(
    engine
        .refreshAhead(date, mode)
        .catchError((Object e) => debugPrint('Inspiration refresh failed: $e')),
  );
  return picked;
});
