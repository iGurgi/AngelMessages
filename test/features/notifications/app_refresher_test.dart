import 'package:angel_messages/core/time/clock.dart';
import 'package:angel_messages/features/notifications/application/app_refresher.dart';
import 'package:angel_messages/features/notifications/application/notification_planner.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
