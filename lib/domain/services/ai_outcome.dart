/// How one request to the user's AI ended.
enum AiOutcome {
  ok,

  /// The provider rejected the key.
  invalidKey,

  /// Quota, credits or rate limit ran out.
  usedUp,

  /// Offline, timeout, or an answer Sela could not use.
  failed,
}

/// The outcome plus the tokens the provider says it used (0 when unknown).
class AiCallReport {
  const AiCallReport(this.outcome, {this.tokens = 0});

  final AiOutcome outcome;
  final int tokens;
}
