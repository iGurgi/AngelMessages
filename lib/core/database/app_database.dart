import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sqlite3/common.dart';

import '../../features/messages/domain/message_theme.dart';
import '../../features/notifications/domain/notification_schedule.dart';
import '../../features/notifications/domain/theme_choice.dart';

part 'app_database.g.dart';

@DataClassName('MessageRow')
class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  DateTimeColumn get updatedAt => dateTime()();

  /// How many times the message has been shown. The messages with the lowest
  /// count are the ones still waiting to be shown in the current cycle.
  IntColumn get shownCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastShownAt => dateTime().nullable()();

  /// Added in schema version 3.
  TextColumn get theme => textEnum<MessageTheme>().nullable()();

  /// When the user saved the message as a favorite, or null if it isn't one.
  /// Added in schema version 4.
  DateTimeColumn get favoritedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A notification waiting to be delivered.
@DataClassName('PlannedSlotRow')
class PlannedSlots extends Table {
  DateTimeColumn get notifyAt => dateTime()();

  /// Null for the final notification, which invites the user back to the app.
  TextColumn get messageId => text().nullable().references(Messages, #id)();

  @override
  Set<Column<Object>> get primaryKey => {notifyAt};
}

/// A table with exactly one row.
@DataClassName('AppSettingsRow')
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();
  TextColumn get schedule => textEnum<NotificationSchedule>().withDefault(
    Constant(NotificationSchedule.angelTimes.name),
  )();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get permissionRequested =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get promptDismissed =>
      boolean().withDefault(const Constant(false))();

  /// Added in schema version 2.
  TextColumn get theme =>
      textEnum<ThemeChoice>().withDefault(Constant(ThemeChoice.system.name))();

  /// Whether Angel Messages Plus was bought. Added in schema version 5.
  BoolColumn get plusOwned => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Messages, PlannedSlots, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database. The app and the background task each run in
  /// their own isolate, so the connection has to be safe to share.
  AppDatabase.onDevice()
    : super(
        driftDatabase(
          name: 'angel_messages',
          native: const DriftNativeOptions(
            shareAcrossIsolates: true,
            setup: configureConnection,
          ),
        ),
      );

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(appSettings).insert(const AppSettingsCompanion());
    },
    onUpgrade: (m, from, _) async {
      if (from < 2) await _addColumn(m, appSettings, appSettings.theme);
      if (from < 3) await _addColumn(m, messages, messages.theme);
      if (from < 4) await _addColumn(m, messages, messages.favoritedAt);
      if (from < 5) await _addColumn(m, appSettings, appSettings.plusOwned);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// The app and the background task may both find an old version and upgrade
  /// at the same time. The write lock makes the second one wait, and it then finds the
  /// column already there.
  Future<void> _addColumn(
    Migrator m,
    TableInfo<Table, Object?> table,
    GeneratedColumn<Object> column,
  ) => writeTransaction(() async {
    final existing = await customSelect(
      'SELECT 1 FROM pragma_table_info(?) WHERE name = ?',
      variables: [Variable(table.actualTableName), Variable(column.name)],
    ).get();
    if (existing.isEmpty) await m.addColumn(table, column);
  });

  /// Runs [action] in a transaction that holds the write lock from the start,
  /// so nothing it reads can be changed by the background task before it
  /// writes.
  Future<T> writeTransaction<T>(Future<T> Function() action) {
    return transaction(() async {
      await customStatement('UPDATE app_settings SET id = id');
      return action();
    });
  }
}

/// The background task may use a separate Flutter engine, where drift cannot
/// share its connection. SQLite then has to wait for the other side's lock.
///
/// Waits at least 5 seconds for that lock. `PRAGMA busy_timeout` can give up
/// after about 70 ms in debug builds and tests, because the Dart profiler
/// interrupts SQLite's own sleeps. Setting it would also replace this handler.
void configureConnection(CommonDatabase db) {
  db.busyHandler = (count) {
    sleep(const Duration(milliseconds: 5));
    return count < 1000;
  };
  db.execute('PRAGMA journal_mode = WAL');
}
