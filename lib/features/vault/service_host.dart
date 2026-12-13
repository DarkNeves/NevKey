/// Returns only a canonical public DNS name. URL paths, queries and fragments
/// never leave this boundary, even when pasted into the service editor.
String? publicServiceHost(String input) {
  final text = input.trim();
  if (text.isEmpty ||
      text.length > 2048 ||
      text.contains(RegExp(r'[@\\\s\x00-\x1f\x7f]'))) {
    return null;
  }
  final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  if (uri == null ||
      !const ['http', 'https'].contains(uri.scheme) ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort) {
    return null;
  }
  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
  if (host.length > 253) return null;
  final labels = host.split('.');
  final hostname = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');
  if (labels.length < 2 ||
      !labels.every(hostname.hasMatch) ||
      !RegExp(r'^[a-z]{2,63}$').hasMatch(labels.last) ||
      const {
        'localhost',
        'local',
        'internal',
        'lan',
        'home',
        'onion',
        'test',
        'invalid',
        'arpa',
      }.contains(labels.last)) {
    return null;
  }
  return host;
}
