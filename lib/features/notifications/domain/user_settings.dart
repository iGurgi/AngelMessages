import 'notification_schedule.dart';
import 'theme_choice.dart';

/// The user's choices, and when messages were last synced.
class UserSettings {
  const UserSettings({
    required this.schedule,
    required this.theme,
    required this.lastSyncedAt,
    required this.permissionRequested,
    required this.promptDismissed,
    required this.plusOwned,
  });

  final NotificationSchedule schedule;
  final ThemeChoice theme;
  final DateTime? lastSyncedAt;

  /// Whether the system permission prompt has been shown.
  final bool permissionRequested;

  /// Whether the user chose "Not now" on the Today screen.
  final bool promptDismissed;

  /// Whether Angel Messages Plus is unlocked. Works offline.
  final bool plusOwned;
}
