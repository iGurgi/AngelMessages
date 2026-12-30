import 'dart:async';

import 'package:angel_messages/app/app.dart';
import 'package:angel_messages/app/router.dart';
import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/data/message_sharer.dart';
import 'package:angel_messages/features/messages/domain/message.dart';
import 'package:angel_messages/features/messages/presentation/message_screen.dart';
import 'package:angel_messages/features/messages/presentation/share_message_button.dart';
import 'package:angel_messages/features/messages/presentation/today_screen.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

const _failure = 'Your message could not be shared.';

void main() {
  final button = find.byTooltip('Share message');

  group('the share sheet', () {
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    const sharer = SystemMessageSharer();

    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('gets the title, a blank line and the body', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return 'some.app';
      });
      await sharer.share(
        testMessage('a'),
        origin: const Rect.fromLTWH(1, 2, 3, 4),
      );
      expect(calls.single.arguments, {
        'text': 'Title a\n\nBody a',
        'subject': 'Title a',
        'originX': 1.0,
        'originY': 2.0,
        'originWidth': 3.0,
        'originHeight': 4.0,
      });
    });

    test('gets no subject when the title is empty', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return 'some.app';
      });
      await sharer.share(testMessage('a', title: ''));
      // iOS rejects an empty subject.
      expect(calls.single.arguments, isNot(contains('subject')));
    });

    test('can be cancelled', () async {
      // What Android and iOS answer when the sheet is closed.
      messenger.setMockMethodCallHandler(channel, (_) async => '');
      await expectLater(sharer.share(testMessage('a')), completes);
    });

    test('throws when it can\'t open', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'Share failed'),
      );
      await expectLater(
        sharer.share(testMessage('a')),
        throwsA(isA<PlatformException>()),
      );
    });
  });

  group('in the app', () {
    /// Starts the app with 'a' on Today and 'b' not shown yet.
    Future<TestApp> start(WidgetTester tester) async {
      final app = TestApp();
      final messages = app.container.read(messageRepositoryProvider);
      await messages.saveMessages([testMessage('a')]);
      await messages.open('a');
      await messages.saveMessages([testMessage('b')]);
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

    Future<void> openMessage(WidgetTester tester, TestApp app) async {
      app.container.read(routerProvider).go(locationForMessage('b'));
      await tester.pumpAndSettle();
      expect(find.text('Body b'), findsOneWidget);
    }

    for (final id in ['a', 'b']) {
      final screen = id == 'a' ? 'Today' : 'an opened message';

      testWidgets('$screen shares the message on screen', (tester) async {
        final app = await start(tester);
        if (id == 'b') await openMessage(tester, app);
        final messages = app.container.read(messageRepositoryProvider);
        Future<Object> state() async => [
          for (final s in await messages.shownStates())
            (s.id, s.count, s.everShown),
        ];
        final shownBefore = await state();
        final queueBefore = {...app.gateway.pending};

        await tester.tap(button);
        await tester.pumpAndSettle();

        final shared = app.sharer.shared.single;
        expect(shared.message, testMessage(id));
        expect(shared.origin, tester.getRect(find.byType(ShareMessageButton)));
        // The fake finishes without an error, as when the user cancels.
        expect(find.text('Body $id'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        expect(await state(), shownBefore);
        expect(app.gateway.pending, queueBefore);
        await stop(tester, app);
      });

      testWidgets('$screen reports a failure', (tester) async {
        final app = await start(tester);
        if (id == 'b') await openMessage(tester, app);
        app.sharer.fails = true;
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.text(_failure), findsOneWidget);
        expect(find.text('Body $id'), findsOneWidget);
        await stop(tester, app);
      });
    }

    testWidgets('screen readers announce the button', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await start(tester);
      expect(
        tester.getSemantics(button),
        isSemantics(
          tooltip: 'Share message',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await stop(tester, app);
      semantics.dispose();
    });
  });

  group('the button is hidden', () {
    final states = <String, Future<Message?> Function()>{
      'while loading': () => Completer<Message?>().future,
      'after an error': () async => throw Exception('failed'),
      'without messages': () async => null,
    };
    for (final MapEntry(key: name, value: load) in states.entries) {
      testWidgets(name, (tester) async {
        for (final screen in const [
          TodayScreen(),
          MessageScreen(messageId: 'a'),
        ]) {
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey(screen),
              retry: (_, _) => null,
              overrides: [
                // The notification prompt also waits for these.
                settingsProvider.overrideWith((_) => Completer<Never>().future),
                notificationStatusProvider.overrideWith(
                  (_) => Completer<Never>().future,
                ),
                currentMessageProvider.overrideWith((_) => load()),
                openedMessageProvider('a').overrideWith((_) => load()),
              ],
              child: MaterialApp(
                theme: buildTheme(Brightness.light),
                home: screen,
              ),
            ),
          );
          await tester.pump();
          expect(find.byType(AppBar), findsOneWidget);
          expect(button, findsNothing);
        }
      });
    }
  });
}
