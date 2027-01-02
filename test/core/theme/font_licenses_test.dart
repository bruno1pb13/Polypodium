import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/theme/font_licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the bundled font is listed with its license', () async {
    LicenseRegistry.reset();
    addTearDown(LicenseRegistry.reset);
    registerFontLicenses();

    final entry = await LicenseRegistry.licenses.single;
    expect(entry.packages, ['Cormorant Garamond']);
    final text = entry.paragraphs.map((p) => p.text).join(' ');
    expect(text, contains('The Cormorant Project Authors'));
    expect(text, contains('SIL OPEN FONT LICENSE'));
  });
}
