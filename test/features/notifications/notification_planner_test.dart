import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/data/message_repository.dart';
import 'package:angel_messages/features/notifications/application/notification_planner.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/notifications/domain/notification_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../support/fakes.dart';

void main() {
  late TestApp app;
  late MessageRepository messages;
  late NotificationPlanner planner;

  setUp(() async {
    app = TestApp();
    messages = app.container.read(messageRepositoryProvider);
    planner = app.container.read(notificationPlannerProvider);
    await messages.saveMessages([
      for (var i = 0; i < 25; i++) testMessage('$i'),
    ]);
  });
  tearDown(() => app.close());

  Future<void> choose(NotificationSchedule schedule) =>
      app.container.read(settingsRepositoryProvider).setSchedule(schedule);

  List<(int, String?)> queue() => [
    for (final n in app.gateway.queue) (n.id, n.messageId),
  ];

  Set<String> localTimes() => {
    for (final n in app.gateway.queue)
      tz.TZDateTime.from(n.at, app.location).toString().substring(11, 16),
  };

  for (final schedule in NotificationSchedule.values) {
    test('fills the queue for ${schedule.name}', () async {
      await choose(schedule);
      await planner.refill();
      final queue = app.gateway.queue;
      expect(queue, hasLength(60));
      expect(localTimes(), hasLength(schedule.times.length));
      expect(queue.last.messageId, isNull);
      expect(queue.last.title, NotificationPlanner.invitationTitle);

      final current = await messages.currentMessage();
      final ids = [current!.id, for (final n in queue.take(59)) n.messageId!];
      expect(ids.take(25).toSet(), hasLength(25));
      expect(ids.skip(25).take(25).toSet(), hasLength(25));
      for (var i = 1; i < ids.length; i++) {
        expect(ids[i], isNot(ids[i - 1]));
      }
    });
  }

  test('running twice changes nothing', () async {
    await planner.refill();
    final before = queue();
    await Future.wait([planner.refill(), planner.refill()]);
    expect(queue(), before);
  });

  test('past slots count as shown and the queue is topped up', () async {
    await planner.refill();
    final before = app.gateway.queue;
    app.now = before[2].at;
    await planner.refill();

    expect((await messages.currentMessage())!.id, before[2].messageId);
    final states = await messages.shownStates();
    expect(states.where((s) => s.count == 1), hasLength(4));
    expect(queue(), hasLength(60));
    expect(queue().take(56), [
      for (final n in before.skip(3).take(56)) (n.id, n.messageId),
    ]);
  });

  test('opening a delivered message does not count it twice', () async {
    await planner.refill();
    final first = app.gateway.queue.first;
    app.now = first.at.add(const Duration(minutes: 1));
    await messages.open(first.messageId!);
    await planner.refill();
    final states = await messages.shownStates();
    expect(states.singleWhere((s) => s.id == first.messageId).count, 1);
  });

  test('changing the schedule replaces the old notifications', () async {
    await planner.refill();
    await choose(.hourly);
    await planner.refill();
    expect(localTimes(), everyElement(endsWith(':00')));
    expect(queue(), hasLength(60));
    expect(app.gateway.maxPendingSeen, lessThanOrEqualTo(60));
  });

  test('turning one of both schedules off removes only its times', () async {
    await choose(.both);
    await planner.refill();
    final before = localTimes();
    expect(before, hasLength(23));

    await choose(.angelTimes);
    await planner.refill();
    final angelTimes = localTimes();
    expect(angelTimes, hasLength(8));
    expect(before.difference(angelTimes), hasLength(15));
    expect(before.difference(angelTimes), everyElement(endsWith(':00')));
    expect(queue(), hasLength(60));
    expect(app.gateway.maxPendingSeen, lessThanOrEqualTo(60));
  });

  test(
    'a time zone change moves notifications to the new local time',
    () async {
      await planner.refill();
      app.location = tz.getLocation('America/New_York');
      await planner.refill();
      expect(queue(), hasLength(60));
      expect(localTimes(), hasLength(8));
      expect(localTimes(), contains('11:11'));
    },
  );

  test('nothing is scheduled without permission', () async {
    await planner.refill();
    app.gateway.enabled = false;
    await planner.refill();
    expect(queue(), isEmpty);
    // The plan stays, so Today keeps changing on schedule.
    expect(await planner.nextSlot(), isNotNull);
    app.gateway.enabled = true;
    await planner.refill();
    expect(queue(), hasLength(60));
  });

  test('uses inexact timing when exact alarms are not allowed', () async {
    app.gateway.exact = false;
    await planner.refill();
    expect(app.gateway.lastExact, isFalse);
  });

  test('a failure does not block later refills', () async {
    final location = app.location;
    app.location = tz.getLocation('UTC');
    app.gateway.failNextStatus = true;
    await expectLater(planner.refill(), throwsException);
    app.location = location;
    await planner.refill();
    expect(queue(), hasLength(60));
  });
}
