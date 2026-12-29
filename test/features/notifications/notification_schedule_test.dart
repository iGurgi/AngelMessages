import 'package:angel_messages/core/time/device_location.dart';
import 'package:angel_messages/features/notifications/domain/notification_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tz_data.initializeTimeZones);

  List<String> local(
    NotificationSchedule schedule,
    String zone,
    DateTime now,
    int count,
  ) {
    final location = tz.getLocation(zone);
    return [
      for (final at in schedule.upcoming(
        now: now,
        location: location,
        count: count,
      ))
        tz.TZDateTime.from(at, location).toString().substring(5, 16),
    ];
  }

  test('angel times', () {
    expect(local(.angelTimes, 'UTC', DateTime.utc(2026, 6, 1), 9), [
      '06-01 11:11', '06-01 12:12', '06-01 13:11', '06-01 14:22', //
      '06-01 15:33', '06-01 16:44', '06-01 17:55', '06-01 22:22',
      '06-02 11:11',
    ]);
  });

  test('every hour runs from 8:00 to 22:00', () {
    final times = local(.hourly, 'UTC', DateTime.utc(2026, 6, 1), 16);
    expect(times.first, '06-01 08:00');
    expect(times[14], '06-01 22:00');
    expect(times.last, '06-02 08:00');
  });

  test('a time that is right now has passed', () {
    expect(local(.angelTimes, 'UTC', DateTime.utc(2026, 6, 1, 11, 11), 1), [
      '06-01 12:12',
    ]);
  });

  test('crosses midnight and the end of the year', () {
    expect(local(.hourly, 'UTC', DateTime.utc(2026, 12, 31, 23, 59), 1), [
      '01-01 08:00',
    ]);
    // Already tomorrow in Auckland.
    expect(
      local(.hourly, 'Pacific/Auckland', DateTime.utc(2026, 6, 1, 12, 30), 1),
      ['06-02 08:00'],
    );
  });

  test('keeps local times across daylight saving changes', () {
    for (final (zone, now) in [
      ('Europe/Berlin', DateTime.utc(2026, 3, 28, 22)),
      ('Europe/Berlin', DateTime.utc(2026, 10, 24, 22)),
      ('America/New_York', DateTime.utc(2026, 3, 8, 4)),
    ]) {
      final times = NotificationSchedule.angelTimes.upcoming(
        now: now,
        location: tz.getLocation(zone),
        count: 16,
      );
      expect(times.toSet(), hasLength(16));
      final labels = local(.angelTimes, zone, now, 16);
      expect(labels.first, endsWith('11:11'));
      expect(labels[8], endsWith('11:11'));
    }
  });

  test('works with a fixed offset when the zone is unknown', () {
    final location = fixedOffsetLocation(const Duration(hours: 5, minutes: 30));
    final next = NotificationSchedule.angelTimes.upcoming(
      now: DateTime.utc(2026, 6, 1),
      location: location,
      count: 1,
    );
    expect(next.single, DateTime.utc(2026, 6, 1, 5, 41));
  });
}
