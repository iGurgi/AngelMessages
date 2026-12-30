import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/notification_schedule.dart';
import '../domain/theme_choice.dart';
import '../domain/user_settings.dart';

/// Stores the user's choices and when messages were last synced.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<UserSettings> load() async {
    final row = await _db.select(_db.appSettings).getSingle();
    return UserSettings(
      schedule: row.schedule,
      theme: row.theme,
      lastSyncedAt: row.lastSyncedAt,
      permissionRequested: row.permissionRequested,
      promptDismissed: row.promptDismissed,
      plusOwned: row.plusOwned,
    );
  }

  Future<void> setSchedule(NotificationSchedule schedule) =>
      _write(AppSettingsCompanion(schedule: Value(schedule)));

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
