import 'package:sela/domain/entities/daily_inspiration.dart';
import 'package:sela/domain/services/inspiration_service.dart';

/// No network: returns what the test sets, and counts the calls.
class FakeInspirationSource implements InspirationSource {
  List<QuoteEntry> quotes = const [];
  String? verse;
  int quoteFetches = 0;
  int verseFetches = 0;

  @override
  Future<List<QuoteEntry>> fetchQuotes() async {
    quoteFetches++;
    return quotes;
  }

  @override
  Future<String?> fetchVerse(String apiReference) async {
    verseFetches++;
    return verse;
  }
}

class FakeInspirationStore implements InspirationStore {
  InspirationState state = const InspirationState();

  @override
  Future<InspirationState> load() async => state;

  @override
  Future<void> save(InspirationState next) async => state = next;
}
