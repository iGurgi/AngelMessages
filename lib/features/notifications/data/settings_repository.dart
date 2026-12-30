import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/message_times.dart';
import '../domain/notification_schedule.dart';
import '../domain/theme_choice.dart';
import '../domain/user_settings.dart';

/// The choice was not saved, because it would leave no times for messages.
class NoMessageTimesException implements Exception {
  const NoMessageTimesException();
}

/// Stores the user's choices and when messages were last synced.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<UserSettings> load() async {
    return _toSettings(await _db.select(_db.appSettings).getSingle());
  }

  static UserSettings _toSettings(AppSettingsRow row) => UserSettings(
    schedule: row.schedule,
    theme: row.theme,
    lastSyncedAt: row.lastSyncedAt,
    permissionRequested: row.permissionRequested,
    promptDismissed: row.promptDismissed,
    plusOwned: row.plusOwned,
    customTimes: row.customTimes,
    quietHours: row.quietHours,
  );

  /// Throws a [NoMessageTimesException] if no message times would be left.
  Future<void> setSchedule(NotificationSchedule schedule) =>
      _changeTimes((row) => row.copyWith(schedule: schedule));

  /// Removes and adds one of the user's own times. With both, it replaces one.
  /// Adding a time that is already there changes nothing.
  ///
  /// Throws a [NoMessageTimesException] if no message times would be left.
  Future<void> changeCustomTimes({TimeOfDaySlot? remove, TimeOfDaySlot? add}) =>
      _changeTimes(
        (row) => row.copyWith(
          customTimes: sortedTimes([
            for (final time in row.customTimes)
              if (time != remove) time,
            ?add,
          ]),
        ),
      );

  /// Null turns quiet hours off.
  ///
  /// Throws a [NoMessageTimesException] if no message times would be left.
  Future<void> setQuietHours(QuietHours? quietHours) =>
      _changeTimes((row) => row.copyWith(quietHours: Value(quietHours)));

  /// Checks and saves in one step, so that quick changes can't add up to one
  /// that leaves no times.
  Future<void> _changeTimes(AppSettingsRow Function(AppSettingsRow) change) =>
      _db.writeTransaction(() async {
        final row = change(await _db.select(_db.appSettings).getSingle());
        final settings = _toSettings(row);
        if (settings.messageTimes.isEmpty ||
            (!row.plusOwned && row.schedule == .none)) {
          throw const NoMessageTimesException();
        }
        await _write(
          AppSettingsCompanion(
            schedule: Value(row.schedule),
            customTimes: Value(row.customTimes),
            quietHours: Value(row.quietHours),
          ),
        );
      });

  Future<void> setTheme(ThemeChoice theme) =>
      _write(AppSettingsCompanion(theme: Value(theme)));

  Future<void> recordSync(DateTime at) =>
      _write(AppSettingsCompanion(lastSyncedAt: Value(at)));

  Future<void> recordPermissionRequest() =>
      _write(const AppSettingsCompanion(permissionRequested: Value(true)));

  Future<void> dismissPrompt() =>
      _write(const AppSettingsCompanion(promptDismissed: Value(true)));

  Future<void> setPlusOwned(bool owned) =>
      _write(AppSettingsCompanion(plusOwned: Value(owned)));

  Future<void> _write(AppSettingsCompanion values) =>
      _db.update(_db.appSettings).write(values);
}
