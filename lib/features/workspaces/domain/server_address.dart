import 'dart:io' show InternetAddress, InternetAddressType;

/// The addresses to try for what the user typed as a server, in order, or an
/// empty list when it can't be one. Spaces and trailing slashes are dropped.
///
/// Without a scheme it is https; a server on the local network, which
/// rarely has a certificate, gets a second chance with http. An address
/// outside it is never downgraded.
List<String> serverUrlCandidates(String input) {
  final text = input.trim().replaceFirst(RegExp(r'/+$'), '');
  if (text.isEmpty || text.endsWith(':') || text.contains(RegExp(r'\s'))) {
    return const [];
  }
  if (RegExp(r'^https?://', caseSensitive: false).hasMatch(text)) {
    return _hasHost(text) ? [text] : const [];
  }
  final withHttps = 'https://$text';
  if (text.contains('://') || !_hasHost(withHttps)) return const [];
  return [
    withHttps,
    if (isPrivateHost(Uri.parse(withHttps).host)) 'http://$text',
  ];
}

bool _hasHost(String url) => Uri.tryParse(url)?.host.isNotEmpty ?? false;

/// Whether a password sent to [url] can be read on its way: plain http to
/// somewhere other than this device, the local network or a VPN.
bool exposesPassword(String url) {
  final uri = Uri.tryParse(url);
  return uri != null && uri.isScheme('http') && !isPrivateHost(uri.host);
}

/// Whether [host] is this device, in the local network or in a Tailscale
/// one (100.64.0.0/10, already encrypted).
bool isPrivateHost(String host) {
  final name = host.toLowerCase();
  final address = InternetAddress.tryParse(name);
  if (address == null) {
    // A name without dots only resolves in the local network.
    return !name.contains('.') ||
        const ['.local', '.localhost', '.lan', '.home.arpa', '.ts.net']
            .any(name.endsWith);
  }
  final b = address.rawAddress;
  if (address.type == InternetAddressType.IPv6) {
    return address.isLoopback ||
        (b[0] & 0xfe) == 0xfc || // fc00::/7, unique local
        (b[0] == 0xfe && (b[1] & 0xc0) == 0x80); // fe80::/10, link local
  }
  return switch (b[0]) {
    10 || 127 => true,
    172 => b[1] >= 16 && b[1] < 32,
    192 => b[1] == 168,
    169 => b[1] == 254,
    100 => b[1] >= 64 && b[1] < 128,
    _ => false,
  };
}

/// The name of a workspace whose garden has none of its own: [base] ("My
/// garden"), told apart by the server's host when it is already [taken].
/// Without a [base] it is the host alone.
String defaultGardenName({
  required String serverUrl,
  String? base,
  Iterable<String> taken = const [],
}) {
  final host = Uri.tryParse(serverUrl)?.host ?? '';
  final server = host.isEmpty ? serverUrl : host.replaceFirst('www.', '');
  if (base == null) return server;
  return taken.contains(base) ? '$base ($server)' : base;
}
