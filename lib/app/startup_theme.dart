import 'dart:developer' as developer;

import '../features/notifications/data/settings_repository.dart';
import '../features/notifications/domain/theme_choice.dart';

/// Reads the saved theme for the first frame. Follows the device if it can't be
/// read or takes longer than [timeout], so the app always opens.
Future<ThemeChoice> loadStartupTheme(
  SettingsRepository settings, {
  Duration timeout = const Duration(seconds: 2),
}) async {
  try {
    return (await settings.load().timeout(timeout)).theme;
  } on Object catch (error, stackTrace) {
    // Also catches errors such as an unknown stored name.
    developer.log(
      'Could not load the theme',
      name: 'theme',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
    return .system;
  }
}
