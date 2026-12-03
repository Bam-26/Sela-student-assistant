/// Same build flags as Flutter's kDebugMode, kept pure Dart for the domain.
/// Release and profile builds never permit cleartext AI traffic.
const allowDevelopmentAiHttp =
    !bool.fromEnvironment('dart.vm.product') &&
    !bool.fromEnvironment('dart.vm.profile');

/// HTTPS in every build. Debug builds may use explicit local HTTP servers.
/// [allowLocalHttp] can further restrict debug; it cannot enable release HTTP.
/// Never allow credentials, query keys or fragments in a base URL.
bool validAiEndpoint(
  Uri uri, {
  bool hasKey = false,
  bool allowLocalHttp = allowDevelopmentAiHttp,
}) {
  if (uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasFragment ||
      uri.hasQuery) {
    return false;
  }
  if (uri.isScheme('https')) return true;
  if (!allowDevelopmentAiHttp || !allowLocalHttp || !uri.isScheme('http')) {
    return false;
  }
  final host = uri.host.toLowerCase();
  if (host == 'localhost' || host == '::1' || host == '[::1]') return true;
  final parts = host.split('.').map(int.tryParse).toList();
  if (parts.length != 4 || parts.any((p) => p == null || p < 0 || p > 255)) {
    return false;
  }
  if (parts[0] == 127) return true;
  if (hasKey) return false;
  return parts[0] == 10 ||
      (parts[0] == 192 && parts[1] == 168) ||
      (parts[0] == 172 && parts[1]! >= 16 && parts[1]! <= 31);
}
