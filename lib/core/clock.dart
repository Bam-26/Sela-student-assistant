/// Source of "now". Inject this everywhere the current time matters so tests
/// can control it (see `test/helpers/fake_clock.dart`).
abstract interface class Clock {
  DateTime now();
}

/// The real wall clock (local time).
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
