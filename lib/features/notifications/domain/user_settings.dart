import 'notification_schedule.dart';

/// The user's choices, and when messages were last synced.
class UserSettings {
  const UserSettings({
    required this.schedule,
    required this.lastSyncedAt,
    required this.permissionRequested,
    required this.promptDismissed,
  });

  final NotificationSchedule schedule;
  final DateTime? lastSyncedAt;

  /// Whether the system permission prompt has been shown.
  final bool permissionRequested;

  /// Whether the user chose "Not now" on the Today screen.
  final bool promptDismissed;
}
