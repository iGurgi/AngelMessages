import 'package:angel_messages/features/background/application/background_refresh.dart';
import 'package:angel_messages/features/home_widget/application/widget_updater.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/notifications/application/app_refresher.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/plus/application/plus_purchases.dart';
import 'package:angel_messages/features/plus/domain/store_purchase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestApp app;

  setUp(() async {
    app = TestApp(api: FakeMessageApi(() => []));
    await app.container.read(messageRepositoryProvider).saveMessages([
      for (final id in ['a', 'b', 'c']) testMessage(id),
    ]);
  });
  tearDown(() => app.close());

  Future<void> own({bool plus = true}) =>
      app.container.read(settingsRepositoryProvider).setPlusOwned(plus);

  /// Refreshes, and waits for the update that it starts.
  Future<void> refresh() async {
    await app.container.read(appRefresherProvider.notifier).refresh();
    await app.container.read(widgetUpdaterProvider).update();
  }

  Future<String> today() async =>
      (await app.container.read(currentMessageProvider.future))!.id;

  List<String?> shownIds() => [
    for (final m in app.widgets.shown!) m.tap.messageId,
  ];

  /// The message a widget shows at [time], chosen like the native code does.
  String? shownAt(DateTime time) =>
      app.widgets.shown!.lastWhere((m) => !m.from.isAfter(time)).tap.messageId;

  test('sends the current message, then every planned one', () async {
    await own();
    await refresh();
    final shown = app.widgets.shown!;
    expect(shown.first.from, app.now);
    expect(shown.first.tap.messageId, await today());

    // The last notification only invites the user back, so it is left out.
    final queue = app.gateway.queue;
    expect(queue.last.messageId, isNull);
    expect(
      [
        for (final m in shown.skip(1))
          (m.from, m.tap.messageId, m.title, m.body),
      ],
      [for (final n in queue.take(59)) (n.at, n.messageId, n.title, n.body)],
    );
  });

  test('shows the same as Today at each message time', () async {
    await own();
    await refresh();
    final planned = app.gateway.queue.take(5).toList();
    // What the widget shows without the app having been opened.
    final expected = [for (final n in planned) shownAt(n.at)];
    final actual = <String>[];
    for (final notification in planned) {
      app.now = notification.at;
      app.container.invalidate(currentMessageProvider);
      actual.add(await today());
    }
    expect(actual, expected);
  });

  test('works with notifications turned off', () async {
    app.gateway.enabled = false;
    await own();
    await refresh();
    expect(app.gateway.pending, isEmpty);
    expect(app.widgets.shown, hasLength(60));
  });

  test('works when notifications fail', () async {
    await own();
    app.gateway.failNextStatus = true;
    await expectLater(runBackgroundRefresh(app.container), throwsException);
    expect(app.widgets.shown, hasLength(60));
  });

  test('follows a changed schedule', () async {
    await own();
    await refresh();
    final refresher = app.container.read(appRefresherProvider.notifier);
    await refresher.changeCustomTimes(add: (hour: 3, minute: 33));
    await refresher.setSchedule(.none);
    await app.container.read(widgetUpdaterProvider).update();
    expect({for (final m in app.widgets.shown!.skip(1)) m.from.minute}, {33});
  });

  test('the background task sends corrected text', () async {
    await own();
    await refresh();
    final before = shownIds();
    final api = app.api! as FakeMessageApi;
    api.respond = () => [
      for (final id in ['a', 'b', 'c']) testMessage(id, title: 'Better $id'),
    ];
    await runBackgroundRefresh(app.container);
    expect(shownIds(), before);
    expect(
      app.widgets.shown!.map((m) => m.title),
      everyElement(startsWith('Better')),
    );
  });

  test('opening a waiting message updates the widgets and Today', () async {
    await own();
    await refresh();
    final today = app.container.listen(currentMessageProvider, (_, _) {});
    final before = (await app.container.read(currentMessageProvider.future))!;
    final waiting = ['a', 'b', 'c'].firstWhere((id) => id != before.id);
    app.now = app.now.add(const Duration(minutes: 1));

    await app.container.read(openedMessageProvider(waiting).future);
    await pumpEventQueue(times: 500);
    expect(shownIds().first, waiting);
    expect(today.read().value!.id, waiting);
  });

  test('without Plus, only an invitation to the Plus screen is sent', () async {
    await refresh();
    final invitation = app.widgets.shown!.single;
    expect(invitation.title, WidgetUpdater.invitationTitle);
    expect(invitation.tap.messageId, isNull);
  });

  test('buying and losing Plus updates the widgets', () async {
    await refresh();
    final purchases = app.container.read(plusPurchasesProvider.notifier);
    app.store.known = [const StorePurchase(.owned)];
    await purchases.check();
    await pumpEventQueue(times: 500);
    expect(app.widgets.shown, hasLength(60));

    app.store.known = [const StorePurchase(.refunded)];
    await purchases.check();
    await pumpEventQueue(times: 500);
    expect(app.widgets.shown!.single.title, WidgetUpdater.invitationTitle);
  });

  test('a failure is not passed on and does not stop later updates', () async {
    await own();
    app.widgets.fails = true;
    await refresh();
    expect(app.widgets.shown, isNull);
    app.widgets.fails = false;
    await refresh();
    expect(app.widgets.shown, hasLength(60));
  });
}
