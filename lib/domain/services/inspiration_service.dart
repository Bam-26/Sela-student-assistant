import '../entities/daily_inspiration.dart';

/// Where fresh quotes and verses come from. Failing (offline, an error) means
/// an empty list or null, never an exception.
abstract class InspirationSource {
  Future<List<QuoteEntry>> fetchQuotes();

  /// The NLT text of [apiReference], or null when it can't be had.
  Future<String?> fetchVerse(String apiReference);
}

/// Keeps [InspirationState] on the device.
abstract class InspirationStore {
  Future<InspirationState> load();
  Future<void> save(InspirationState state);
}
