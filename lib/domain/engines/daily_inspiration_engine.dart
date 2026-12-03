import '../entities/app_settings.dart';
import '../entities/daily_inspiration.dart';
import '../entities/time_types.dart';
import '../services/inspiration_service.dart';
import 'inspiration_quotes.dart';
import 'inspiration_verses.dart';
import 'nlt_verses.dart';

/// Picks what Today shows. The first thing shown on a day is kept until
/// local midnight: a line picked offline is not swapped when the phone comes
/// online later. Pure Dart; the network and storage are behind interfaces.
class DailyInspirationEngine {
  DailyInspirationEngine({
    required this.source,
    required this.store,
    this.bundledVerses = nltVerses,
  });

  final InspirationSource source;
  final InspirationStore store;

  /// NLT text shipped with the app, by API reference.
  final Map<String, String> bundledVerses;

  /// Fetch a new batch when fewer unused quotes than this remain.
  static const lowQuotes = 5;

  /// Verses for this many coming days are kept ready for offline days.
  static const versesAhead = 14;

  static const _epoch = LocalDate(2024, 1, 1);

  /// The line for [date] in [mode]; null when [mode] is none.
  Future<DailyInspiration?> today(LocalDate date, InspirationMode mode) async {
    if (mode == InspirationMode.none) return null;
    final state = await store.load();
    final current = state.current;
    if (current != null &&
        current.date == date &&
        state.mode == mode &&
        !(mode == InspirationMode.verse &&
            current.kind != InspirationKind.verse)) {
      return current;
    }
    final day = date.differenceInDays(_epoch);
    final wantsVerse =
        mode == InspirationMode.verse ||
        (mode == InspirationMode.mix && day.isOdd);
    var verses = state.verses;
    DailyInspiration? verse;
    if (wantsVerse) {
      final ref = verseRefs[day % verseRefs.length];
      final text =
          verses[ref.apiReference] ??
          bundledVerses[ref.apiReference] ??
          await source.fetchVerse(ref.apiReference);
      if (text != null) {
        verses = {...verses, ref.apiReference: text};
        verse = DailyInspiration(
          date: date,
          kind: InspirationKind.verse,
          text: text,
          source: ref.reference,
          translation: 'NLT',
        );
      } else {
        // Public-domain WEB fallback: Bible mode must never become a quote.
        verse = DailyInspiration(
          date: date,
          kind: InspirationKind.verse,
          text: 'When I am afraid, I will put my trust in you.',
          source: 'Psalm 56:3',
          translation: 'WEB',
        );
      }
    }
    // Verse modes retain Bible content even when NLT is unavailable.
    final (picked, quotes) = verse != null
        ? (verse, state.quotes)
        : await _quote(date, day, state.quotes);
    await store.save(
      InspirationState(
        current: picked,
        mode: mode,
        quotes: quotes,
        verses: verses,
      ),
    );
    return picked;
  }

  /// Gets the coming days ready while online. Never touches today's line.
  Future<void> refreshAhead(LocalDate date, InspirationMode mode) async {
    if (mode == InspirationMode.none) return;
    if (mode != InspirationMode.verse) await refreshQuotesIfLow();
    if (mode != InspirationMode.quote) await refreshVerses(date);
  }

  /// Tops up the stored quotes for the coming days. Never touches today's.
  Future<void> refreshQuotesIfLow() async {
    final state = await store.load();
    if (state.quotes.length >= lowQuotes) return;
    final fresh = await source.fetchQuotes();
    if (fresh.isEmpty) return;
    // Loaded again: today's line may have been picked during the fetch.
    final latest = await store.load();
    await store.save(
      InspirationState(
        current: latest.current,
        mode: latest.mode,
        quotes: {...latest.quotes, ...fresh}.toList(),
        verses: latest.verses,
      ),
    );
  }

  /// Fetches the verses of the next [versesAhead] days that aren't stored.
  /// Stops at the first failure: the phone is probably offline.
  Future<void> refreshVerses(LocalDate date) async {
    final stored = (await store.load()).verses;
    final fresh = <String, String>{};
    final day = date.differenceInDays(_epoch);
    for (var i = 1; i <= versesAhead; i++) {
      final ref = verseRefs[(day + i) % verseRefs.length].apiReference;
      if (stored.containsKey(ref) ||
          fresh.containsKey(ref) ||
          bundledVerses.containsKey(ref)) {
        continue;
      }
      final text = await source.fetchVerse(ref);
      if (text == null) break;
      fresh[ref] = text;
    }
    if (fresh.isEmpty) return;
    final latest = await store.load();
    await store.save(
      InspirationState(
        current: latest.current,
        mode: latest.mode,
        quotes: latest.quotes,
        verses: {...latest.verses, ...fresh},
      ),
    );
  }

  Future<(DailyInspiration, List<QuoteEntry>)> _quote(
    LocalDate date,
    int day,
    List<QuoteEntry> stored,
  ) async {
    final quotes = stored.isEmpty ? await source.fetchQuotes() : stored;
    if (quotes.isEmpty) {
      final text = bundledQuotes[day % bundledQuotes.length];
      return (
        DailyInspiration(date: date, kind: InspirationKind.quote, text: text),
        const <QuoteEntry>[],
      );
    }
    final next = quotes.first;
    return (
      DailyInspiration(
        date: date,
        kind: InspirationKind.quote,
        text: next.text,
        source: next.author,
        fromZenQuotes: true,
      ),
      quotes.sublist(1),
    );
  }
}
