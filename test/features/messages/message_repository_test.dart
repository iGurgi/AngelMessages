import 'dart:io';

import 'package:angel_messages/core/database/app_database.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/data/message_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestApp app;
  late MessageRepository messages;

  setUp(() {
    app = TestApp();
    messages = app.container.read(messageRepositoryProvider);
  });
  tearDown(() => app.close());

  Future<Map<String, int>> counts() async => {
    for (final s in await messages.shownStates()) s.id: s.count,
  };

  test('the first launch has bundled messages and shows one of them', () async {
    final first = await messages.currentMessage();
    expect(first, isNotNull);
    expect(await counts(), hasLength(greaterThanOrEqualTo(20)));
    expect((await counts()).values.where((c) => c == 1), hasLength(1));
    expect(await messages.currentMessage(), first);
  });

  test('saving updates content but not shown counts', () async {
    await messages.saveMessages([testMessage('a')]);
    await messages.open('a');
    await messages.saveMessages([testMessage('a', title: 'New title')]);
    expect((await messages.find('a'))!.title, 'New title');
    expect(await counts(), {'a': 1});
  });

  test('saving returns how many messages were new', () async {
    expect(await messages.saveMessages([testMessage('a')]), 1);
    expect(
      await messages.saveMessages([
        testMessage('a', title: 'New title'),
        testMessage('b'),
        testMessage('c'),
      ]),
      2,
    );
    expect(await messages.saveMessages([testMessage('a')]), 0);
    expect(await messages.saveMessages([]), 0);
  });

  test('new messages start at the lowest current count', () async {
    await messages.saveMessages([testMessage('a')]);
    await messages.open('a');
    await messages.saveMessages([testMessage('b')]);
    expect(await counts(), {'a': 1, 'b': 1});
    await messages.open('b');
    expect(await counts(), {'a': 1, 'b': 2});
  });

  test('opening marks a message as shown once per cycle', () async {
    await messages.saveMessages([testMessage('a'), testMessage('b')]);
    await messages.open('a');
    await messages.open('a');
    expect(await counts(), {'a': 1, 'b': 0});
    await messages.open('b');
    await messages.open('b');
    expect(await counts(), {'a': 1, 'b': 1});
  });

  test('Today keeps changing after the clock was ahead', () async {
    await messages.saveMessages([
      for (final id in ['a', 'b', 'c', 'd']) testMessage(id),
    ]);
    final realTime = app.now;
    app.now = realTime.add(const Duration(days: 30));
    // Not in alphabetical order, so that a tie cannot pass by chance.
    for (final id in ['c', 'a', 'b']) {
      await messages.open(id);
      app.now = app.now.add(const Duration(hours: 1));
    }

    app.now = realTime;
    expect((await messages.currentMessage())!.id, 'b');
    // Even within the same second, a newly shown message comes first.
    await messages.open('d');
    expect((await messages.currentMessage())!.id, 'd');
    expect(await counts(), {'a': 1, 'b': 1, 'c': 1, 'd': 1});
  });

  test(
    'a planned message replaces one shown while the clock was ahead',
    () async {
      await messages.saveMessages([testMessage('a'), testMessage('b')]);
      final realTime = app.now;
      app.now = realTime.add(const Duration(days: 30));
      await messages.open('a');

      app.now = realTime;
      await messages.recordPastSlots();
      final slot = realTime.add(const Duration(hours: 1));
      await app.db
          .into(app.db.plannedSlots)
          .insert(
            PlannedSlotsCompanion.insert(
              notifyAt: slot,
              messageId: const Value('b'),
            ),
          );
      app.now = slot;
      expect((await messages.currentMessage())!.id, 'b');
    },
  );

  test('opening an unknown message returns null', () async {
    expect(await messages.open('missing'), isNull);
  });

  test('shown status survives a restart', () async {
    final dir = Directory.systemTemp.createTempSync('angel_messages');
    addTearDown(() => dir.deleteSync(recursive: true));
    AppDatabase open() => AppDatabase(NativeDatabase(File('${dir.path}/db')));

    final before = TestApp(database: open());
    final repository = before.container.read(messageRepositoryProvider);
    await repository.saveMessages([testMessage('a'), testMessage('b')]);
    await repository.open('b');
    await before.close();

    final after = TestApp(database: open());
    addTearDown(after.close);
    final reopened = after.container.read(messageRepositoryProvider);
    expect((await reopened.currentMessage())!.id, 'b');
    expect(
      {for (final s in await reopened.shownStates()) s.id: s.count},
      {'a': 0, 'b': 1},
    );
  });

  test('two connections do not lose each other\'s updates', () async {
    final dir = Directory.systemTemp.createTempSync('angel_messages');
    addTearDown(() => dir.deleteSync(recursive: true));
    AppDatabase open() => AppDatabase(
      NativeDatabase.createInBackground(
        File('${dir.path}/db'),
        setup: configureConnection,
      ),
    );
    final one = TestApp(database: open());
    addTearDown(one.close);
    final first = one.container.read(messageRepositoryProvider);
    await first.saveMessages([for (var i = 0; i < 40; i++) testMessage('$i')]);
    final two = TestApp(database: open());
    addTearDown(two.close);
    final second = two.container.read(messageRepositoryProvider);

    await Future.wait([
      for (var i = 0; i < 40; i++) (i.isEven ? first : second).open('$i'),
    ]);
    expect([
      for (final s in await first.shownStates()) s.count,
    ], everyElement(1));
  });

  test('a write waits for a connection that holds the lock', () async {
    final dir = Directory.systemTemp.createTempSync('angel_messages');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db');
    final waiting = TestApp(
      database: AppDatabase(
        NativeDatabase.createInBackground(file, setup: configureConnection),
      ),
    );
    addTearDown(waiting.close);
    final repository = waiting.container.read(messageRepositoryProvider);
    await repository.saveMessages([testMessage('a')]);

    final holder = sqlite3.open(file.path);
    addTearDown(holder.close);
    holder.execute('BEGIN IMMEDIATE');
    var released = false;
    final write = repository.open('a').then((_) => released);
    await Future<void>.delayed(const Duration(seconds: 1));
    released = true;
    holder.execute('COMMIT');

    expect(
      await write,
      isTrue,
      reason: 'the write finished before the release',
    );
    expect((await repository.shownStates()).single.count, 1);
  });
}
