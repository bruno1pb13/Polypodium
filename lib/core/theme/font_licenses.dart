import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const fontLicenseAsset = 'assets/fonts/OFL.txt';

/// Lists the bundled Cormorant Garamond font in the licenses page. Flutter
/// only collects the licenses of packages, not of fonts in the app itself.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Cormorant Garamond'],
      await rootBundle.loadString(fontLicenseAsset),
    );
  });
}
