import 'dart:io';

import 'package:angel_messages/core/database/app_database.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/domain/message_theme.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/notifications/domain/message_times.dart';
import 'package:angel_messages/features/notifications/domain/notification_schedule.dart';
import 'package:angel_messages/features/notifications/domain/theme_choice.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../support/fakes.dart';

/// The tables exactly as version 1 of the app created them.
const _version1 = '''
CREATE TABLE "messages" ("id" TEXT NOT NULL, "title" TEXT NOT NULL, "body" TEXT NOT NULL, "updated_at" INTEGER NOT NULL, "shown_count" INTEGER NOT NULL DEFAULT 0, "last_shown_at" INTEGER NULL, PRIMARY KEY ("id"));
CREATE TABLE "planned_slots" ("notify_at" INTEGER NOT NULL, "message_id" TEXT NULL REFERENCES messages (id), PRIMARY KEY ("notify_at"));
CREATE TABLE "app_settings" ("id" INTEGER NOT NULL DEFAULT 0, "schedule" TEXT NOT NULL DEFAULT 'angelTimes', "last_synced_at" INTEGER NULL, "permission_requested" INTEGER NOT NULL DEFAULT 0 CHECK ("permission_requested" IN (0, 1)), "prompt_dismissed" INTEGER NOT NULL DEFAULT 0 CHECK ("prompt_dismissed" IN (0, 1)), PRIMARY KEY ("id"));
INSERT INTO messages VALUES ('a', 'Title a', 'Body a', 1700000000, 3, 1700000100);
INSERT INTO messages VALUES ('b', 'Title b', 'Body b', 1700000000, 2, NULL);
INSERT INTO planned_slots VALUES (1800000000, 'b'), (1800003600, NULL);
INSERT INTO app_settings VALUES (1, 'both', 1700000200, 1, 1);
PRAGMA user_version = 1;
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late File file;

  /// A plain connection, to look at the file without the app's code.
  late Database raw;

  setUp(() {
    final dir = Directory.systemTemp.createTempSync('angel_messages');
    addTearDown(() => dir.deleteSync(recursive: true));
    file = File('${dir.path}/db');
    raw = sqlite3.open(file.path);
    addTearDown(raw.close);
    configureConnection(raw);
    raw.execute(_version1);
  });

  TestApp open() {
    final app = TestApp(
      database: AppDatabase(
        NativeDatabase.createInBackground(file, setup: configureConnection),
      ),
    );
    addTearDown(app.close);
    return app;
  }

  Map<String, List<List<Object?>>> contents() => {
    for (final (table, columns) in [
      ('messages', 'id, title, body, updated_at, shown_count, last_shown_at'),
      ('planned_slots', '*'),
      (
        'app_settings',
        'id, schedule, last_synced_at, permission_requested, prompt_dismissed',
      ),
    ])
      table: raw.select('SELECT $columns FROM $table ORDER BY 1').rows,
  };

  test('updating from version 1 keeps everything', () async {
    final before = contents();
    final app = open();
    final settings = await app.container
        .read(settingsRepositoryProvider)
        .load();

    expect(settings.theme, ThemeChoice.system);
    expect(settings.schedule, NotificationSchedule.both);
    expect(settings.permissionRequested, isTrue);
    expect(settings.promptDismissed, isTrue);
    expect(settings.plusOwned, isFalse);
    expect(
      settings.lastSyncedAt!.isAtSameMomentAs(
        DateTime.fromMillisecondsSinceEpoch(1700000200 * 1000),
      ),
      isTrue,
    );
    expect(contents(), before);
    expect(raw.userVersion, 6);
    final states = await app.container
        .read(messageRepositoryProvider)
        .shownStates();
    expect({for (final s in states) s.id: s.count}, {'a': 3, 'b': 2});
  });

  test('an updated database has the same columns as a new one', () async {
    final updated = open();
    final fresh = TestApp();
    addTearDown(fresh.close);
    Future<List<Map<String, Object?>>> columns(TestApp app) async => [
      for (final table in ['app_settings', 'messages'])
        for (final row
            in await app.db
                .customSelect("SELECT * FROM pragma_table_info('$table')")
                .get())
          row.data,
    ];
    expect(await columns(updated), await columns(fresh));
  });

  test('updating from version 2 keeps the chosen app theme', () async {
    raw.execute('''
ALTER TABLE app_settings ADD COLUMN "theme" TEXT NOT NULL DEFAULT 'system';
UPDATE app_settings SET theme = 'dark';
PRAGMA user_version = 2;
''');
    final before = contents();
    final app = open();
    final settings = app.container.read(settingsRepositoryProvider);
    expect((await settings.load()).theme, ThemeChoice.dark);
    final messages = app.container.read(messageRepositoryProvider);
    expect((await messages.find('a'))!.theme, isNull);
    expect(contents(), before);
    expect(raw.userVersion, 6);
  });

  test('updating from version 3 keeps themes and has no favorites', () async {
    raw.execute('''
ALTER TABLE app_settings ADD COLUMN "theme" TEXT NOT NULL DEFAULT 'dark';
ALTER TABLE messages ADD COLUMN "theme" TEXT NULL;
UPDATE messages SET theme = 'sky' WHERE id = 'a';
PRAGMA user_version = 3;
''');
    final before = contents();
    final app = open();
    final messages = app.container.read(messageRepositoryProvider);
    expect(await messages.watchFavorites().first, isEmpty);
    expect((await messages.find('a'))!.theme, MessageTheme.sky);
    final settings = app.container.read(settingsRepositoryProvider);
    expect((await settings.load()).theme, ThemeChoice.dark);
    expect(contents(), before);
    expect(raw.userVersion, 6);

    await messages.saveFavorite('a', DateTime.utc(2026));
    final favorites = await messages.watchFavorites().first;
    expect(favorites.single.message.id, 'a');
    expect(contents(), before);
  });

  test(
    'updating from version 4 keeps favorites and starts without Plus',
    () async {
      raw.execute('''
ALTER TABLE app_settings ADD COLUMN "theme" TEXT NOT NULL DEFAULT 'dark';
ALTER TABLE messages ADD COLUMN "theme" TEXT NULL;
ALTER TABLE messages ADD COLUMN "favorited_at" INTEGER NULL;
UPDATE messages SET favorited_at = 1700000300 WHERE id = 'b';
PRAGMA user_version = 4;
''');
      final before = contents();
      final app = open();
      final settings = app.container.read(settingsRepositoryProvider);
      expect((await settings.load()).plusOwned, isFalse);
      expect((await settings.load()).theme, ThemeChoice.dark);
      final messages = app.container.read(messageRepositoryProvider);
      expect((await messages.watchFavorites().first).single.message.id, 'b');
      expect(contents(), before);
      expect(raw.userVersion, 6);

      await settings.setPlusOwned(true);
      expect(contents(), before);
      // As after a restart, or in the background task.
      final reopened = open().container.read(settingsRepositoryProvider);
      expect((await reopened.load()).plusOwned, isTrue);
    },
  );

  for (final schedule in ['angelTimes', 'hourly', 'both']) {
    for (final owned in [false, true]) {
      test('updating from version 5 keeps $schedule, '
          '${owned ? 'with' : 'without'} Plus', () async {
        raw.execute('''
ALTER TABLE app_settings ADD COLUMN "theme" TEXT NOT NULL DEFAULT 'dark';
ALTER TABLE app_settings ADD COLUMN "plus_owned" INTEGER NOT NULL DEFAULT 0 CHECK ("plus_owned" IN (0, 1));
ALTER TABLE messages ADD COLUMN "theme" TEXT NULL;
ALTER TABLE messages ADD COLUMN "favorited_at" INTEGER NULL;
UPDATE app_settings SET schedule = '$schedule', plus_owned = ${owned ? 1 : 0};
PRAGMA user_version = 5;
''');
        final before = contents();
        final repository = open().container.read(settingsRepositoryProvider);
        final settings = await repository.load();
        expect(settings.schedule.name, schedule);
        expect(settings.messageTimes, settings.schedule.times);
        expect(settings.plusOwned, owned);
        expect(settings.theme, ThemeChoice.dark);
        expect(settings.customTimes, isEmpty);
        expect(settings.quietHours, isNull);
        expect(contents(), before);
        expect(raw.userVersion, 6);

        const time = (hour: 3, minute: 33);
        const quiet = QuietHours(
          start: (hour: 22, minute: 0),
          end: (hour: 7, minute: 5),
        );
        await repository.changeCustomTimes(add: time);
        await repository.setQuietHours(quiet);
        // As after a restart, or in the background task.
        final reopened = await open().container
            .read(settingsRepositoryProvider)
            .load();
        expect(reopened.customTimes, [time]);
        expect(reopened.quietHours, quiet);
      });
    }
  }

  test('the app and the background task can update together', () async {
    final before = contents();
    // While this lock is held, both connections find version 1 and wait.
    raw.execute('BEGIN IMMEDIATE');
    final loads = [
      for (final app in [open(), open()])
        app.container.read(settingsRepositoryProvider).load(),
    ];
    final both = Future.wait(loads);
    await Future<void>.delayed(const Duration(seconds: 1));
    raw.execute('COMMIT');

    expect((await both).map((s) => s.theme), [
      ThemeChoice.system,
      ThemeChoice.system,
    ]);
    expect(contents(), before);
    expect(raw.userVersion, 6);
  });

  test('an update that stopped before saving its version continues', () async {
    await open().container.read(settingsRepositoryProvider).load();
    raw.userVersion = 1;
    final settings = open().container.read(settingsRepositoryProvider);
    expect((await settings.load()).theme, ThemeChoice.system);
    expect(raw.userVersion, 6);
  });
}
