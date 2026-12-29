import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Adds the license of the bundled title font to the app's licenses.
void registerFontLicense() => LicenseRegistry.addLicense(() async* {
  yield LicenseEntryWithLineBreaks([
    titleFontFamily,
  ], await rootBundle.loadString('assets/fonts/OFL.txt'));
});
