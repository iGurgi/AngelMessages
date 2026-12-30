import 'package:angel_messages/app/app.dart';
import 'package:angel_messages/app/router.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/notifications/application/app_refresher.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/plus/domain/store_purchase.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  /// Starts the app with one message, 'a', plus any [extra] ones.
  Future<TestApp> start(
    WidgetTester tester, {
    FakeNotificationGateway? gateway,
    FakeMessageApi? api,
    List<String> extra = const [],
    double textScale = 1,
  }) async {
    final app = TestApp(gateway: gateway, api: api);
    final messages = app.container.read(messageRepositoryProvider);
    await messages.saveMessages([testMessage('a')]);
    await messages.open('a');
    await messages.saveMessages([for (final id in extra) testMessage(id)]);

    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    if (textScale > 1) {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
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

  testWidgets('Today shows the current message', (tester) async {
    final app = await start(tester);
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Body a'), findsOneWidget);
    expect(find.text('Turn on notifications'), findsNothing);
    await stop(tester, app);
  });

  testWidgets('Today moves on when a notification time passes', (tester) async {
    final app = await start(tester, extra: ['b']);
    final next = app.gateway.queue.first;
    final wait = next.at.difference(app.now) + const Duration(seconds: 1);
    app.now = app.now.add(wait);
    await tester.pump(wait);
    await tester.pumpAndSettle();
    expect(find.text('Title b'), findsOneWidget);
    await stop(tester, app);
  });

  testWidgets('works offline', (tester) async {
    final api = FakeMessageApi.offline();
    final app = await start(tester, api: api);
    expect(api.calls, 1);
    expect(find.text('Title a'), findsOneWidget);
    await stop(tester, app);
  });

  testWidgets('a tapped notification opens its message', (tester) async {
    final app = await start(tester, extra: ['b/ä ?']);
    await goTo(tester, app, locationForMessage('b/ä ?'));
    expect(find.text('Body b/ä ?'), findsOneWidget);
    final states = await app.container
        .read(messageRepositoryProvider)
        .shownStates();
    expect(states.singleWhere((s) => s.id == 'b/ä ?').everShown, isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Angel Messages'), findsOneWidget);
    await stop(tester, app);
  });

  testWidgets('a tap that launches the app opens its message', (tester) async {
    final app = TestApp();
    await app.container.read(messageRepositoryProvider).saveMessages([
      testMessage('a'),
    ]);
    app.container.read(routerProvider).go(locationForMessage('a'));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: const AngelMessagesApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Body a'), findsOneWidget);
    await stop(tester, app);
    await app.db.close();
  });

  testWidgets('unknown messages and locations open Today', (tester) async {
    final app = await start(tester);
    for (final location in ['/message/missing', '/nowhere']) {
      await goTo(tester, app, location);
      expect(find.text('Angel Messages'), findsOneWidget);
      expect(find.text('Title a'), findsOneWidget);
    }
    await stop(tester, app);
  });

  testWidgets('Settings changes the schedule', (tester) async {
    final app = await start(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications are on'), findsOneWidget);

    await tester.tap(find.text('Every hour'));
    await tester.pumpAndSettle();
    final settings = await app.container
        .read(settingsRepositoryProvider)
        .load();
    expect(settings.schedule.name, 'both');
    expect(app.gateway.queue.map((n) => n.at.minute), containsAll([0, 11]));

    await tester.tap(find.text('Angel times'));
    await tester.pumpAndSettle();
    expect(app.gateway.queue, hasLength(60));
    expect(app.gateway.queue.map((n) => n.at.minute), everyElement(0));
    await stop(tester, app);
  });

  testWidgets('Settings opens Plus, and going back returns', (tester) async {
    final app = await start(tester);
    await goTo(tester, app, settingsLocation);
    await tester.scrollUntilVisible(find.text('Angel Messages Plus'), 100);
    await tester.ensureVisible(find.text('Angel Messages Plus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Angel Messages Plus'));
    await tester.pumpAndSettle();
    expect(find.text('Buy for €4.99'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await stop(tester, app);
  });

  testWidgets('without Plus, custom times and quiet hours open Plus', (
    tester,
  ) async {
    final app = await start(tester);
    await goTo(tester, app, settingsLocation);
    await tester.scrollUntilVisible(find.text('Customize'), 100);
    await tester.ensureVisible(find.text('Customize'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customize'));
    await tester.pumpAndSettle();
    for (final title in ['Your own times', 'Quiet hours']) {
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text('Buy for €4.99'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Customize'), findsOneWidget);
    }
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await stop(tester, app);
  });

  testWidgets('a refund brings back the free schedule', (tester) async {
    final app = await start(tester);
    final settings = app.container.read(settingsRepositoryProvider);
    Set<int> minutes() => {for (final n in app.gateway.queue) n.at.minute};
    app.store.report(const StorePurchase(.owned));
    await tester.pumpAndSettle();
    await goTo(tester, app, settingsLocation);
    final refresher = app.container.read(appRefresherProvider.notifier);
    await refresher.changeCustomTimes(add: (hour: 3, minute: 33));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Angel times'));
    await tester.pumpAndSettle();
    expect(minutes(), {33});

    app.store.known = [const StorePurchase(.refunded)];
    app.store.report(const StorePurchase(.refunded));
    await tester.pumpAndSettle();
    expect(minutes(), {11, 12, 22, 33, 44, 55});
    final tile = find.ancestor(
      of: find.text('Angel times'),
      matching: find.byType(CheckboxListTile),
    );
    expect(tester.widget<CheckboxListTile>(tile).value, isTrue);
    expect((await settings.load()).customTimes, hasLength(1));

    // Buying Plus again brings the custom choices back.
    app.store.report(const StorePurchase(.owned));
    await tester.pumpAndSettle();
    expect(minutes(), {33});
    await stop(tester, app);
  });

  testWidgets('opening the app finds a purchase approved while it was closed', (
    tester,
  ) async {
    final app = await start(tester);
    final settings = app.container.read(settingsRepositoryProvider);
    expect((await settings.load()).plusOwned, isFalse);
    app.store.known = [const StorePurchase(.owned)];
    tester.binding
      ..handleAppLifecycleStateChanged(.inactive)
      ..handleAppLifecycleStateChanged(.resumed);
    await tester.pumpAndSettle();
    expect((await settings.load()).plusOwned, isTrue);
    expect(app.store.restores, 0);
    await stop(tester, app);
  });

  testWidgets('without the store the rest of the app works', (tester) async {
    final app = TestApp();
    app.store.offline = true;
    final messages = app.container.read(messageRepositoryProvider);
    await messages.saveMessages([testMessage('a')]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: const AngelMessagesApp(),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(app.close);
    expect(find.text('Title a'), findsOneWidget);
    expect(find.byTooltip('Share message'), findsOneWidget);
    expect(app.gateway.pending, hasLength(60));
    await stop(tester, app);
  });

  testWidgets('explains notifications before asking', (tester) async {
    final gateway = FakeNotificationGateway(enabled: false, exact: false);
    final app = await start(tester, gateway: gateway);
    await tester.tap(find.text('Turn on notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Messages at meaningful times'), findsOneWidget);
    expect(gateway.permissionRequests, 0);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(gateway.permissionRequests, 1);
    expect(gateway.pending, hasLength(60));

    expect(find.text('Arrive right on time'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(gateway.exactRequests, 1);
    expect(find.text('Turn on notifications'), findsNothing);
    await stop(tester, app);
  });

  testWidgets('refused permission links to system settings', (tester) async {
    final gateway = FakeNotificationGateway(enabled: false)
      ..grantsPermission = false;
    final app = await start(tester, gateway: gateway);
    await tester.tap(find.text('Turn on notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Turn on notifications'), findsNothing);

    await goTo(tester, app, settingsLocation);
    await tester.tap(find.text('Notifications are off'));
    await tester.pumpAndSettle();
    expect(gateway.permissionRequests, 1);
    expect(gateway.settingsOpened, 1);
    await stop(tester, app);
  });

  testWidgets('the prompt can be dismissed', (tester) async {
    final gateway = FakeNotificationGateway(enabled: false);
    final app = await start(tester, gateway: gateway);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Turn on notifications'), findsNothing);
    expect(gateway.permissionRequests, 0);
    await stop(tester, app);
  });

  testWidgets('every screen fits a small phone with large text', (
    tester,
  ) async {
    final gateway = FakeNotificationGateway(enabled: false);
    final app = await start(tester, gateway: gateway, textScale: 3);
    // An overflow fails the test by itself.
    for (final location in [
      todayLocation,
      locationForMessage('a'),
      favoritesLocation,
      settingsLocation,
      customizeLocation,
      plusLocation,
    ]) {
      await goTo(tester, app, location);
      expect(tester.takeException(), isNull);
    }
    await app.container
        .read(messageRepositoryProvider)
        .saveFavorite('a', app.now);
    for (final location in [favoritesLocation, locationForFavorite('a')]) {
      await goTo(tester, app, location);
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    await goTo(tester, app, todayLocation);
    final title = tester.renderObject<RenderParagraph>(
      find.text('Angel Messages'),
    );
    expect(title.didExceedMaxLines, isFalse);
    expect(
      tester.getRect(find.text('Angel Messages')).right,
      lessThanOrEqualTo(tester.getRect(find.byTooltip('Share message')).left),
    );
    expect(
      tester.getRect(find.text('Angel Messages')).left,
      greaterThanOrEqualTo(tester.getRect(find.byTooltip('Favorites')).right),
    );
    await stop(tester, app);
  });
}
