import 'package:angel_messages/features/notifications/domain/message_times.dart';
import 'package:angel_messages/features/notifications/domain/notification_schedule.dart';
import 'package:angel_messages/features/notifications/domain/theme_choice.dart';
import 'package:angel_messages/features/notifications/domain/user_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tz_data.initializeTimeZones);

  TimeOfDaySlot at(int hour, [int minute = 0]) => (hour: hour, minute: minute);

  UserSettings settings({
    NotificationSchedule schedule = .angelTimes,
    bool plusOwned = true,
    List<TimeOfDaySlot> customTimes = const [],
    QuietHours? quietHours,
  }) => UserSettings(
    schedule: schedule,
    theme: ThemeChoice.system,
    lastSyncedAt: null,
    permissionRequested: false,
    promptDismissed: false,
    plusOwned: plusOwned,
    customTimes: customTimes,
    quietHours: quietHours,
  );

  List<String> local(List<TimeOfDaySlot> times, String zone, DateTime now) {
    final location = tz.getLocation(zone);
    return [
      for (final time in upcomingTimes(
        times,
        now: now,
        location: location,
        count: 4,
      ))
        tz.TZDateTime.from(time, location).toString().substring(5, 16),
    ];
  }

  group('quiet hours', () {
    test('include the start but not the end', () {
      final quiet = QuietHours(start: at(13), end: at(15, 30));
      expect(quiet.contains(at(12, 59)), isFalse);
      expect(quiet.contains(at(13)), isTrue);
      expect(quiet.contains(at(15, 29)), isTrue);
      expect(quiet.contains(at(15, 30)), isFalse);
    });

    test('can run past midnight', () {
      final quiet = QuietHours(start: at(22), end: at(7));
      expect(quiet.contains(at(21, 59)), isFalse);
      expect(quiet.contains(at(22)), isTrue);
      expect(quiet.contains(at(0)), isTrue);
      expect(quiet.contains(at(6, 59)), isTrue);
      expect(quiet.contains(at(7)), isFalse);
    });
  });

  group('message times', () {
    test('combine schedules and custom times without duplicates', () {
      final times = settings(customTimes: [at(4, 44), at(11, 11), at(3, 33)])
          .messageTimes;
      expect(times, [
        at(3, 33),
        at(4, 44),
        ...NotificationSchedule.angelTimes.times,
      ]);
    });

    test('can be custom times alone', () {
      expect(settings(schedule: .none, customTimes: [at(3, 33)]).messageTimes, [
        at(3, 33),
      ]);
    });

    test('leave out quiet hours for every schedule', () {
      final times = settings(
        schedule: .both,
        customTimes: [at(3, 33), at(21, 21)],
        quietHours: QuietHours(start: at(22), end: at(9)),
      ).messageTimes;
      expect(times.first, at(9));
      expect(times.last, at(21, 21));
    });

    test('use only the free choice without Plus', () {
      final quiet = QuietHours(start: at(9), end: at(20));
      for (final (schedule, expected) in [
        (NotificationSchedule.hourly, NotificationSchedule.hourly),
        (NotificationSchedule.both, NotificationSchedule.both),
        (NotificationSchedule.none, NotificationSchedule.angelTimes),
      ]) {
        final free = settings(
          schedule: schedule,
          plusOwned: false,
          customTimes: [at(3, 33)],
          quietHours: quiet,
        );
        expect(free.activeSchedule, expected);
        expect(free.messageTimes, expected.times);
      }
    });
  });

  group('upcoming times', () {
    test('are empty without any times', () {
      expect(local([], 'UTC', DateTime.utc(2026)), isEmpty);
    });

    test('are sorted and used once', () {
      expect(
        local([at(4, 44), at(3, 33), at(4, 44)], 'UTC', DateTime.utc(2026)),
        ['01-01 03:33', '01-01 04:44', '01-02 03:33', '01-02 04:44'],
      );
    });

    test('leave out a time that daylight saving skips', () {
      for (final (zone, now, days) in [
        ('Europe/Berlin', DateTime.utc(2026, 3, 28, 12), ['03-29', '03-30']),
        ('America/New_York', DateTime.utc(2026, 3, 7, 12), ['03-08', '03-09']),
      ]) {
        // 2:30 does not exist on the first day, and must not become 3:30.
        expect(local([at(2, 30), at(3, 30)], zone, now), [
          '${days[0]} 03:30',
          '${days[1]} 02:30',
          '${days[1]} 03:30',
          endsWith('02:30'),
        ]);
      }
    });

    test('use a time once when it happens twice', () {
      for (final (zone, now, days) in [
        ('Europe/Berlin', DateTime.utc(2026, 10, 24, 12), ['10-25', '10-26']),
        ('Europe/London', DateTime.utc(2026, 10, 24, 12), ['10-25', '10-26']),
        (
          'America/New_York',
          DateTime.utc(2026, 10, 31, 12),
          ['11-01', '11-02'],
        ),
      ]) {
        expect(local([at(1, 30), at(2, 30)], zone, now), [
          for (final day in days) ...['$day 01:30', '$day 02:30'],
        ]);
      }
    });
  });
}
