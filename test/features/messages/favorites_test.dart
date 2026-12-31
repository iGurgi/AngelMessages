import 'dart:async';

import 'package:angel_messages/app/app.dart';
import 'package:angel_messages/app/router.dart';
import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/core/database/app_database.dart';
import 'package:angel_messages/features/messages/application/favorites.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/domain/favorite.dart';
import 'package:angel_messages/features/messages/domain/message.dart';
import 'package:angel_messages/features/messages/presentation/favorite_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

const _failure = 'Your favorites could not be changed. Please try again.';

/// Makes the database reject changes to favorites.
Future<void> breakFavorites(AppDatabase db) => db.customStatement(
  'CREATE TRIGGER broken BEFORE UPDATE OF favorited_at ON messages '
  "BEGIN SELECT RAISE(ABORT, 'broken'); END",
);

Future<void> repairFavorites(AppDatabase db) =>
    db.customStatement('DROP TRIGGER broken');

void main() {
  group('the shared list', () {
    late TestApp app;
    late Favorites favorites;

    setUp(() async {
      app = TestApp();
      await app.container.read(messageRepositoryProvider).saveMessages([
        for (final id in ['a', 'b', 'c']) testMessage(id),
      ]);
      app.container.listen(favoritesProvider, (_, _) {});
      await app.container.read(favoritesProvider.future);
      favorites = app.container.read(favoritesProvider.notifier);
    });
    tearDown(() => app.close());

    List<String> shown() => [
      for (final f in app.container.read(favoritesProvider).requireValue)
        f.message.id,
    ];
    Future<List<String>> stored() async => [
      for (final f
          in await app.container
              .read(messageRepositoryProvider)
              .watchFavorites()
              .first)
        f.message.id,
    ];

    test('changes before the change is stored', () async {
      final save = favorites.save(testMessage('a'));
      expect(shown(), ['a']);
      await save;
      expect(await stored(), ['a']);
      final remove = favorites.remove('a');
      expect(shown(), isEmpty);
      await remove;
      await pumpEventQueue();
      expect(shown(), isEmpty);
      expect(await stored(), isEmpty);
    });

    test('is newest first within a second and after a clock change', () async {
      await favorites.save(testMessage('b'));
      await favorites.save(testMessage('a'));
      app.now = app.now.subtract(const Duration(days: 30));
      await favorites.save(testMessage('c'));
      await pumpEventQueue();
      expect(shown(), ['c', 'a', 'b']);
      expect(await stored(), ['c', 'a', 'b']);
    });

    test('puts a restored favorite back in its place', () async {
      for (final id in ['a', 'b', 'c']) {
        await favorites.save(testMessage(id));
      }
      await pumpEventQueue();
      final Favorite removed = app.container
          .read(favoritesProvider)
          .requireValue[1];
      await favorites.remove('b');
      final restore = favorites.restore(removed);
      expect(shown(), ['c', 'b', 'a']);
      await restore;
      expect(await stored(), ['c', 'b', 'a']);
    });

    test('leaves a favorite that was saved again in its place', () async {
      await favorites.save(testMessage('a'));
      await favorites.save(testMessage('b'));
      await pumpEventQueue();
      final Favorite removed = app.container
          .read(favoritesProvider)
          .requireValue[1];
      await favorites.remove('a');
      await favorites.save(testMessage('a'));
      await favorites.restore(removed);
      expect(shown(), ['a', 'b']);
      await pumpEventQueue();
      expect(shown(), ['a', 'b']);
      expect(await stored(), ['a', 'b']);
    });

    test('keeps a finished change when another follows at once', () async {
      final lists = <List<String>>[];
      app.container.listen(favoritesProvider, (_, _) => lists.add(shown()));
      await favorites.save(testMessage('a'));
      await favorites.save(testMessage('b'));
      await favorites.remove('a');
      await favorites.save(testMessage('c'));
      await pumpEventQueue();
      // The database may report a list that is already shown.
      final changes = [
        for (final (index, list) in lists.indexed)
          if (index == 0 || list.join() != lists[index - 1].join()) list,
      ];
      expect(changes, [
        ['a'],
        ['b', 'a'],
        ['b'],
        ['c', 'b'],
      ]);
    });

    test('ends with the last of several quick changes', () async {
      await Future.wait([
        favorites.save(testMessage('a')),
        favorites.remove('a'),
        favorites.save(testMessage('a')),
        favorites.save(testMessage('b')),
        favorites.remove('b'),
      ]);
      await pumpEventQueue();
      expect(shown(), ['a']);
      expect(await stored(), ['a']);
    });

    test('takes back only a change that fails', () async {
      await favorites.save(testMessage('a'));
      await pumpEventQueue();
      await breakFavorites(app.db);
      await expectLater(favorites.save(testMessage('b')), throwsA(anything));
      expect(shown(), ['a']);
      await expectLater(favorites.remove('a'), throwsA(anything));
      expect(shown(), ['a']);

      // A failure doesn't hold up later changes.
      await repairFavorites(app.db);
      await favorites.save(testMessage('b'));
      expect(await stored(), ['b', 'a']);
    });
  });

  group('in the app', () {
    final save = find.byTooltip('Save to favorites');
    final remove = find.byTooltip('Remove from favorites');

    /// Starts the app with 'a' on Today, and 'b' and 'c' not shown yet.
    Future<TestApp> start(
      WidgetTester tester, {
      List<String> saved = const [],
    }) async {
      final app = TestApp();
      final messages = app.container.read(messageRepositoryProvider);
      await messages.saveMessages([testMessage('a')]);
      await messages.open('a');
      await messages.saveMessages([testMessage('b'), testMessage('c')]);
      for (final (index, id) in saved.indexed) {
        await messages.saveFavorite(
          id,
          app.now.subtract(Duration(days: index)),
        );
      }
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: app.container,
          child: const AngelMessagesApp(),
        ),
      );
      await tester.pumpAndSettle();
      // Runs before the framework checks for leftover timers.
      addTearDown(app.close);
      return app;
    }

    /// Stops the timer that waits for the next planned slot.
    Future<void> stop(WidgetTester tester, TestApp app) async {
      await tester.pumpWidget(const SizedBox());
      app.container.dispose();
      await tester.pump();
    }

    Future<void> goTo(WidgetTester tester, TestApp app, String location) async {
      app.container.read(routerProvider).go(location);
      await tester.pumpAndSettle();
    }

    /// Everything that favorites must not change.
    Future<Object> shownState(TestApp app) async => [
      for (final row in await app.db.select(app.db.messages).get())
        (row.id, row.shownCount, row.lastShownAt),
      ...await app.db.select(app.db.plannedSlots).get(),
      for (final n in app.gateway.queue) (n.id, n.at),
    ];

    /// Reads the rows, because `first` on a stream leaves the test's fake time.
    Future<List<String>> stored(TestApp app) async => [
      for (final row in await app.db.select(app.db.messages).get())
        if (row.favoritedAt != null) row.id,
    ];

    for (final (screen, location, id) in [
      ('Today', todayLocation, 'a'),
      ('an opened message', locationForMessage('b'), 'b'),
    ]) {
      testWidgets('$screen saves and removes the message', (tester) async {
        final app = await start(tester);
        await goTo(tester, app, location);
        final before = await shownState(app);

        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(remove, findsOneWidget);
        expect(await stored(app), [id]);

        await tester.tap(remove);
        await tester.pumpAndSettle();
        expect(save, findsOneWidget);
        expect(await stored(app), isEmpty);
        expect(await shownState(app), before);
        await stop(tester, app);
      });

      testWidgets('$screen takes back a change that fails', (tester) async {
        final app = await start(tester, saved: ['c']);
        await goTo(tester, app, location);
        await breakFavorites(app.db);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(find.text(_failure), findsOneWidget);
        expect(save, findsOneWidget);
        expect(await stored(app), ['c']);
        await stop(tester, app);
      });
    }

    testWidgets('screen readers hear the action and the state', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await start(tester);
      expect(
        tester.getSemantics(save),
        isSemantics(
          tooltip: 'Save to favorites',
          value: 'Not saved',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(remove),
        isSemantics(
          tooltip: 'Remove from favorites',
          value: 'Saved',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await stop(tester, app);
      semantics.dispose();
    });

    testWidgets('an empty list explains how to save', (tester) async {
      final app = await start(tester);
      await tester.tap(find.byTooltip('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('No favorites yet'), findsOneWidget);
      expect(
        find.text('Tap the heart below a message to save it here.'),
        findsOneWidget,
      );
      await stop(tester, app);
    });

    testWidgets('opening a favorite does not count as showing it', (
      tester,
    ) async {
      final app = await start(tester, saved: ['b', 'c']);
      final before = await shownState(app);
      await tester.tap(find.byTooltip('Favorites'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Title b')).dy,
        lessThan(tester.getTopLeft(find.text('Title c')).dy),
      );

      await tester.tap(find.text('Title c'));
      await tester.pumpAndSettle();
      expect(find.text('Message'), findsOneWidget);
      expect(find.text('Body c'), findsOneWidget);
      expect(find.byTooltip('Share message'), findsOneWidget);
      expect(await shownState(app), before);

      // Removing it here leaves the message open and updates the list.
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.text('Body c'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Title b'), findsOneWidget);
      expect(find.text('Title c'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Title a'), findsOneWidget);
      expect(await shownState(app), before);
      await stop(tester, app);
    });

    testWidgets('an unknown favorite opens the list', (tester) async {
      final app = await start(tester, saved: ['b']);
      await goTo(tester, app, locationForFavorite('missing'));
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Title b'), findsOneWidget);
      await stop(tester, app);
    });

    testWidgets('Undo returns a favorite to its place', (tester) async {
      final app = await start(tester, saved: ['a', 'b', 'c']);
      await goTo(tester, app, favoritesLocation);
      final place = tester.getTopLeft(find.text('Title b'));
      await tester.tap(remove.at(1));
      await tester.pumpAndSettle();
      expect(find.text('Title b'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Title b')), place);
      await stop(tester, app);
    });

    testWidgets('Undo works after leaving the list', (tester) async {
      final app = await start(tester, saved: ['a']);
      await goTo(tester, app, favoritesLocation);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.text('No favorites yet'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(save, findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(remove, findsOneWidget);
      await stop(tester, app);
    });

    testWidgets('the Undo message goes away by itself', (tester) async {
      final app = await start(tester, saved: ['a']);
      await goTo(tester, app, favoritesLocation);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      await stop(tester, app);
    });

    testWidgets('a removal that fails returns to the list', (tester) async {
      final app = await start(tester, saved: ['a']);
      await goTo(tester, app, favoritesLocation);
      await breakFavorites(app.db);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.text(_failure), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
      expect(find.text('Title a'), findsOneWidget);
      await stop(tester, app);
    });

    testWidgets('the list shows corrected text', (tester) async {
      final app = await start(tester, saved: ['b']);
      await goTo(tester, app, favoritesLocation);
      await app.container.read(messageRepositoryProvider).saveMessages([
        testMessage('b', title: 'Corrected'),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Corrected'), findsOneWidget);
      await stop(tester, app);
    });
  });

  final states = <String, AsyncValue<Message?>>{
    'while loading': const AsyncLoading(),
    'after an error': AsyncError('failed', StackTrace.empty),
    'without messages': const AsyncData(null),
  };
  for (final MapEntry(key: name, value: state) in states.entries) {
    testWidgets('the heart is hidden $name', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            home: FavoriteButton(message: state),
          ),
        ),
      );
      expect(find.byType(IconButton), findsNothing);
    });
  }

  testWidgets('the heart waits for the favorites to load', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [favoritesProvider.overrideWith(_LoadingFavorites.new)],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: FavoriteButton(message: AsyncData(testMessage('a'))),
          ),
        ),
      ),
    );
    final heart = tester.widget<IconButton>(find.byType(IconButton));
    expect(heart.onPressed, isNull);
  });
}

class _LoadingFavorites extends Favorites {
  @override
  Stream<List<Favorite>> build() => StreamController<List<Favorite>>().stream;
}
