import 'message_times.dart';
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
    this.customTimes = const [],
    this.quietHours,
  });

  /// The most times a user can add. With both free schedules, that is 33 a day,
  /// so a full notification queue lasts well over a day even if the daily
  /// background refresh is late.
  static const maxCustomTimes = 10;

  /// The stored choice. Use [activeSchedule] for the one that applies.
  final NotificationSchedule schedule;

  /// Times added with Plus, in order. Kept but not used without Plus.
  final List<TimeOfDaySlot> customTimes;

  /// Set with Plus. Kept but not used without Plus.
  final QuietHours? quietHours;

  final ThemeChoice theme;
  final DateTime? lastSyncedAt;

  /// Whether the system permission prompt has been shown.
  final bool permissionRequested;

  /// Whether the user chose "Not now" on the Today screen.
  final bool promptDismissed;

  /// Whether Angel Messages Plus is unlocked. Works offline.
  final bool plusOwned;

  /// The free schedule in use. Only Plus owners can have none.
  NotificationSchedule get activeSchedule =>
      schedule == .none && !plusOwned ? .angelTimes : schedule;

  /// The daily times messages arrive, in order and without duplicates.
  List<TimeOfDaySlot> get messageTimes {
    if (!plusOwned) return activeSchedule.times;
    return [
      for (final time in sortedTimes([...schedule.times, ...customTimes]))
        if (!(quietHours?.contains(time) ?? false)) time,
    ];
  }
}
