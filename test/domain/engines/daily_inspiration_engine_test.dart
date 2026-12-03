import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/http_inspiration_source.dart';
import 'package:sela/domain/engines/daily_inspiration_engine.dart';
import 'package:sela/domain/engines/inspiration_quotes.dart';
import 'package:sela/domain/engines/inspiration_verses.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/daily_inspiration.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../../helpers/fake_inspiration.dart';

void main() {
  const monday = LocalDate(2026, 11, 2);
  const tuesday = LocalDate(2026, 11, 3);
  const a = QuoteEntry('Quote A', 'Author A');
  const b = QuoteEntry('Quote B', 'Author B');

  late FakeInspirationSource source;
  late FakeInspirationStore store;
  late DailyInspirationEngine engine;

  setUp(() {
    source = FakeInspirationSource();
    store = FakeInspirationStore();
    // Stays empty here whatever the generated file holds.
    engine = DailyInspirationEngine(
      source: source,
      store: store,
      bundledVerses: const {},
    );
  });

  test('none shows nothing and fetches nothing', () async {
    expect(await engine.today(monday, InspirationMode.none), isNull);
    expect(source.quoteFetches, 0);
  });

  test('offline first thing: the bundled quote stays all day', () async {
    final morning = await engine.today(monday, InspirationMode.quote);
    expect(bundledQuotes, contains(morning!.text));
    expect(morning.fromZenQuotes, isFalse);

    source.quotes = const [a, b];
    final evening = await engine.today(monday, InspirationMode.quote);
    expect(evening, morning);
  });

  test('a new day takes the next stored quote', () async {
    source.quotes = const [a, b];
    final first = await engine.today(monday, InspirationMode.quote);
    expect(first!.text, 'Quote A');
    expect(first.source, 'Author A');
    expect(first.fromZenQuotes, isTrue);

    final second = await engine.today(tuesday, InspirationMode.quote);
    expect(second!.text, 'Quote B');
    expect(source.quoteFetches, 1);
  });

  test('refresh tops up the batch without changing today', () async {
    source.quotes = const [a];
    final shown = await engine.today(monday, InspirationMode.quote);
    source.quotes = const [b];
    await engine.refreshQuotesIfLow();
    expect(store.state.current, shown);
    expect(store.state.quotes, const [b]);
  });

  test('refresh leaves a full batch alone', () async {
    store.state = InspirationState(
      quotes: [
        for (var i = 0; i < DailyInspirationEngine.lowQuotes; i++)
          QuoteEntry('q$i', ''),
      ],
    );
    await engine.refreshQuotesIfLow();
    expect(source.quoteFetches, 0);
  });

  test('verse: always the NLT, and locked for the day', () async {
    source.verse = 'Text from the NLT.';
    final first = await engine.today(monday, InspirationMode.verse);
    expect(first!.kind, InspirationKind.verse);
    expect(first.translation, 'NLT');
    expect(first.text, 'Text from the NLT.');
    expect(first.source, isNotEmpty);

    source.verse = 'Something else.';
    expect(await engine.today(monday, InspirationMode.verse), first);
    expect(source.verseFetches, 1);
  });

  test(
    'no NLT yet and offline: a WEB verse, kept all day even online',
    () async {
      final offline = await engine.today(monday, InspirationMode.verse);
      expect(offline!.kind, InspirationKind.verse);
      expect(offline.translation, 'WEB');

      source.verse = 'Text from the NLT.';
      expect(await engine.today(monday, InspirationMode.verse), offline);

      final next = await engine.today(tuesday, InspirationMode.verse);
      expect(next!.translation, 'NLT');
    },
  );

  test('verses fetched ahead work offline', () async {
    source.verse = 'Stored NLT.';
    await engine.refreshVerses(monday);
    expect(source.verseFetches, DailyInspirationEngine.versesAhead);
    expect(store.state.current, isNull);

    source.verse = null;
    final offline = await engine.today(tuesday, InspirationMode.verse);
    expect(offline!.text, 'Stored NLT.');
    expect(offline.translation, 'NLT');
  });

  test('bundled NLT shows on a first launch offline, no network', () async {
    final bundled = DailyInspirationEngine(
      source: source,
      store: store,
      bundledVerses: {
        for (final r in verseRefs) r.apiReference: 'Bundled NLT.',
      },
    );
    final verse = await bundled.today(monday, InspirationMode.verse);
    expect(verse!.text, 'Bundled NLT.');
    expect(verse.translation, 'NLT');

    await bundled.refreshVerses(monday);
    expect(source.verseFetches, 0);
  });

  test('fetching ahead stops at the first failure', () async {
    await engine.refreshVerses(monday);
    expect(source.verseFetches, 1);
    expect(store.state.verses, isEmpty);
  });

  test('fetching ahead skips what the choice never shows', () async {
    await engine.refreshAhead(monday, InspirationMode.none);
    await engine.refreshAhead(monday, InspirationMode.quote);
    expect(source.verseFetches, 0);
    final quotes = source.quoteFetches;
    await engine.refreshAhead(monday, InspirationMode.verse);
    expect(source.quoteFetches, quotes);
  });

  test('mix alternates by day', () async {
    source.quotes = const [a, b];
    source.verse = 'Text from the NLT.';
    final one = await engine.today(monday, InspirationMode.mix);
    final two = await engine.today(tuesday, InspirationMode.mix);
    expect({one!.kind, two!.kind}, InspirationKind.values.toSet());
  });

  test('changing the choice picks again, the same day', () async {
    source.quotes = const [a];
    source.verse = 'Text from the NLT.';
    await engine.today(monday, InspirationMode.quote);
    final verse = await engine.today(monday, InspirationMode.verse);
    expect(verse!.kind, InspirationKind.verse);
  });

  test('state survives JSON', () async {
    source.quotes = const [a, b];
    source.verse = 'Text from the NLT.';
    await engine.today(monday, InspirationMode.verse);
    expect(InspirationState.fromJson(store.state.toJson()), store.state);
  });

  group('parseZenQuotes', () {
    test('reads quotes, drops the rate-limit notice and long ones', () {
      final quotes = parseZenQuotes([
        {'q': ' Good one ', 'a': 'Someone', 'h': '<b>x</b>'},
        {'q': 'Too many requests.', 'a': 'zenquotes.io'},
        {'q': 'x' * 201, 'a': 'Long'},
        {'a': 'No text'},
        'not a map',
      ]);
      expect(quotes, const [QuoteEntry('Good one', 'Someone')]);
    });
  });
}
