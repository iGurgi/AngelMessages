import 'dart:async';

import 'package:angel_messages/core/time/clock.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/domain/message.dart';
import 'package:angel_messages/features/messages/domain/message_sync_result.dart';
import 'package:angel_messages/features/notifications/application/app_refresher.dart';
import 'package:angel_messages/features/notifications/application/notification_planner.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  testWidgets('a database error does not stop later refreshes', (tester) async {
    final now = DateTime.utc(2026, 6, 1, 6);
    final planner = _FakePlanner(next: now.add(const Duration(hours: 1)))
      ..failNextSlot = true;
    final container = ProviderContainer(
      overrides: [
        notificationPlannerProvider.overrideWithValue(planner),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    // Completes normally, because callers do not wait for it.
    await container.read(appRefresherProvider.notifier).refresh();
    expect(planner.refills, 1);

    planner.failNextSlot = false;
    await tester.pump(const Duration(minutes: 1));
    expect(planner.refills, 2);

    // The timer for the next slot is running again.
    await tester.pump(const Duration(minutes: 59));
    expect(planner.refills, 2);
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    expect(planner.refills, 3);

    container.dispose();
  });

  group('checking for messages', () {
    late FakeMessageApi api;
    late TestApp app;

    setUp(() async {
      api = FakeMessageApi(() => []);
      app = TestApp(api: api);
      await app.container.read(messageRepositoryProvider).saveMessages([
        for (final id in ['a', 'b', 'c']) testMessage(id),
      ]);
    });
    tearDown(() => app.close());

    AppRefresher refresher() =>
        app.container.read(appRefresherProvider.notifier);

    Future<DateTime?> lastDownload() async =>
        (await app.container.read(settingsRepositoryProvider).load())
            .lastSyncedAt;

    List<(DateTime, String?, String)> queue() => [
      for (final n in app.gateway.queue) (n.at, n.messageId, n.title),
    ];

    test('downloads even if the last download was recent', () async {
      await refresher().onAppOpened();
      await refresher().onAppOpened();
      expect(api.calls, 1);

      app.now = app.now.add(const Duration(minutes: 1));
      expect(await refresher().checkForMessages(), isA<MessagesUpdated>());
      expect(api.calls, 2);
      expect((await lastDownload())!.isAtSameMomentAs(app.now), isTrue);
    });

    test('joins an automatic download', () async {
      final response = Completer<List<Message>>();
      api.respond = () => response.future;
      final opened = refresher().onAppOpened();
      while (api.calls == 0) {
        await Future<void>.delayed(Duration.zero);
      }
      final check = refresher().checkForMessages();
      response.complete([testMessage('d')]);
      await opened;
      expect(
        await check,
        isA<MessagesUpdated>().having((r) => r.newMessages, 'newMessages', 1),
      );
      expect(api.calls, 1);
    });

    test('shows corrected text without changing the order', () async {
      await refresher().refresh();
      final before = queue();
      final current = (await app.container.read(
        currentMessageProvider.future,
      ))!;
      api.respond = () => [
        for (final id in ['a', 'b', 'c']) testMessage(id, title: 'Better $id'),
      ];
      await refresher().checkForMessages();

      final after = await app.container.read(currentMessageProvider.future);
      expect(after!.id, current.id);
      expect(after.title, 'Better ${current.id}');
      expect(queue(), [
        for (final (at, id, title) in before)
          (at, id, id == null ? title : 'Better $id'),
      ]);
    });

    for (final (name, fail) in [
      ('offline', FakeMessageApi.offline().respond),
      ('failed', () => throw const FormatException('broken')),
    ]) {
      test('a check that ends as $name changes nothing', () async {
        await refresher().onAppOpened();
        final messages = app.container.read(messageRepositoryProvider);
        Future<List<Object>> state() async => [
          for (final s in await messages.shownStates()) (s.id, s.count),
          ...queue(),
          (await lastDownload())!,
        ];
        final before = await state();

        api.respond = fail;
        app.now = app.now.add(const Duration(minutes: 1));
        final result = await refresher().checkForMessages();
        expect(result, isNot(isA<MessagesUpdated>()));
        expect(await state(), before);
      });
    }
  });
}

class _FakePlanner extends Fake implements NotificationPlanner {
  _FakePlanner({required this.next});

  final DateTime next;
  bool failNextSlot = false;
  int refills = 0;

  @override
  Future<void> refill() async => refills++;

  @override
  Future<DateTime?> nextSlot() async {
    if (failNextSlot) throw Exception('Database unavailable');
    return next;
  }
}
