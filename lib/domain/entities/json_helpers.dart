import 'time_types.dart';

/// Shared JSON (backup) conversions for entities.
///
/// Instants are stored as epoch milliseconds and read back as local
/// [DateTime]s, so entities round-trip with millisecond precision.
abstract final class JsonX {
  static int? instant(DateTime? value) => value?.millisecondsSinceEpoch;

  static DateTime? readInstant(Object? value) => value == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch((value as num).toInt());

  static DateTime readInstantRequired(Object? value) => readInstant(value)!;

  static String? date(LocalDate? value) => value?.toIso();

  static LocalDate? readDate(Object? value) =>
      value == null ? null : LocalDate.parse(value as String);

  static int? readInt(Object? value) => (value as num?)?.toInt();

  static List<String> readStrings(Object? value) =>
      (value as List<Object?>? ?? const []).cast<String>().toList();

  static List<int> readInts(Object? value) =>
      (value as List<Object?>? ?? const [])
          .map((e) => (e! as num).toInt())
          .toList();

  /// Enum lookup by name with a fallback for unknown/missing values.
  static T readEnum<T extends Enum>(List<T> values, Object? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}

/// Sentinel used by `copyWith` to tell "not passed" apart from `null`.
const Object unset = _Unset();

class _Unset {
  const _Unset();
}
