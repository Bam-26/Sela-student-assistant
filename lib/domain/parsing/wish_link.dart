/// A web address in free text.
final wishLinkPattern = RegExp(
  r'(?<![\p{L}\p{N}])(?:https?://|www\.)\S+',
  caseSensitive: false,
  unicode: true,
);

final _scheme = RegExp(r'^[a-z][a-z0-9+.\-]*:', caseSensitive: false);
final _webScheme = RegExp(r'^https?://', caseSensitive: false);

/// [raw] as a web link (`https://` is added when missing), or null when it
/// is empty, not a web address, or uses any other scheme such as
/// `javascript:`.
String? normalizeWishLink(String? raw) {
  final text = raw?.trim() ?? '';
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  final hasWebScheme = _webScheme.hasMatch(text);
  if (!hasWebScheme && _scheme.hasMatch(text)) return null;
  final url = hasWebScheme ? text : 'https://$text';
  final host = Uri.tryParse(url)?.host ?? '';
  return host.contains('.') ? url : null;
}
