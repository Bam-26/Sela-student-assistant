import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'clock.dart';

/// The app-wide clock. Override in tests with a `FakeClock`.
final clockProvider = Provider<Clock>((ref) => const SystemClock());
