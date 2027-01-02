import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/features/workspaces/domain/server_address.dart';

void main() {
  test('what was typed becomes an address', () {
    expect(serverUrlCandidates('  https://srv.test/ '), ['https://srv.test']);
    expect(serverUrlCandidates('http://srv.test:80//'), ['http://srv.test:80']);
    expect(serverUrlCandidates('HTTPS://srv.test/app/'),
        ['HTTPS://srv.test/app']);
    expect(serverUrlCandidates('srv.test:8443'), ['https://srv.test:8443']);
    expect(serverUrlCandidates('localhost:8080'),
        ['https://localhost:8080', 'http://localhost:8080']);
    for (final bad in ['', '   ', 'https://', 'ftp://srv.test', 'my server']) {
      expect(serverUrlCandidates(bad), isEmpty, reason: bad);
    }
  });

  test('only plain http to a public address exposes the password', () {
    for (final safe in [
      'https://srv.test', 'http://localhost:8080', 'http://127.0.0.1',
      'http://10.1.2.3', 'http://172.16.0.1', 'http://172.31.9.9',
      'http://192.168.0.10:8080', 'http://100.64.0.1', 'http://100.127.1.1',
      'http://raspberry.local', 'http://raspberry:8080', 'http://[::1]:8080',
      'http://[fd7a:115c:a1e0::1]', 'http://box.tail1234.ts.net',
    ]) {
      expect(exposesPassword(safe), isFalse, reason: safe);
    }
    for (final exposed in [
      'http://srv.test', 'http://8.8.8.8', 'http://172.32.0.1',
      'http://100.128.0.1', 'http://192.169.0.1', 'http://[2001:db8::1]',
      'http://local.evil.com',
    ]) {
      expect(exposesPassword(exposed), isTrue, reason: exposed);
    }
  });

  test('a garden without a name gets a friendly one', () {
    const url = 'https://www.plantas.example:8443/api';
    expect(defaultGardenName(serverUrl: url), 'plantas.example');
    expect(defaultGardenName(serverUrl: url, base: 'Meu jardim'), 'Meu jardim');
    expect(
        defaultGardenName(
            serverUrl: url, base: 'Meu jardim', taken: ['Meu jardim']),
        'Meu jardim (plantas.example)');
  });
}
