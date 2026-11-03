/// Addresses for the daily quote and verse. Neither is a secret: the NLT key
/// lives only in the Vercel project (see vercel/README.md).
abstract final class InspirationConfig {
  /// No key needed. ZenQuotes allows 5 requests per 30 seconds.
  static const String quotesUrl = 'https://zenquotes.io/api/quotes';

  /// Linked wherever a ZenQuotes quote is shown, as they ask.
  static const String zenQuotesSite = 'https://zenquotes.io/';

  /// The deployed Vercel function, set when building:
  /// `flutter run --dart-define=VERSE_PROXY_URL=https://…/api/verse`.
  /// Empty: only verses in the app or already stored can show.
  static const String verseProxyUrl = String.fromEnvironment('VERSE_PROXY_URL');

  /// Give up (and use what's on the device) after this long.
  static const Duration timeout = Duration(seconds: 5);

  /// Longer quotes don't fit under the date.
  static const int maxQuoteLength = 200;
}
