import 'package:timezone/timezone.dart' as tz;

typedef TimeOfDaySlot = ({int hour, int minute});

/// The schedules a user can choose from.
enum NotificationSchedule {
  angelTimes([
    (hour: 11, minute: 11),
    (hour: 12, minute: 12),
    (hour: 13, minute: 11),
    (hour: 14, minute: 22),
    (hour: 15, minute: 33),
    (hour: 16, minute: 44),
    (hour: 17, minute: 55),
    (hour: 22, minute: 22),
  ]),
  hourly([
    (hour: 8, minute: 0),
    (hour: 9, minute: 0),
    (hour: 10, minute: 0),
    (hour: 11, minute: 0),
    (hour: 12, minute: 0),
    (hour: 13, minute: 0),
    (hour: 14, minute: 0),
    (hour: 15, minute: 0),
    (hour: 16, minute: 0),
    (hour: 17, minute: 0),
    (hour: 18, minute: 0),
    (hour: 19, minute: 0),
    (hour: 20, minute: 0),
    (hour: 21, minute: 0),
    (hour: 22, minute: 0),
  ]),

  /// [angelTimes] and [hourly] together.
  both([
    (hour: 8, minute: 0),
    (hour: 9, minute: 0),
    (hour: 10, minute: 0),
    (hour: 11, minute: 0),
    (hour: 11, minute: 11),
    (hour: 12, minute: 0),
    (hour: 12, minute: 12),
    (hour: 13, minute: 0),
    (hour: 13, minute: 11),
    (hour: 14, minute: 0),
    (hour: 14, minute: 22),
    (hour: 15, minute: 0),
    (hour: 15, minute: 33),
    (hour: 16, minute: 0),
    (hour: 16, minute: 44),
    (hour: 17, minute: 0),
    (hour: 17, minute: 55),
    (hour: 18, minute: 0),
    (hour: 19, minute: 0),
    (hour: 20, minute: 0),
    (hour: 21, minute: 0),
    (hour: 22, minute: 0),
    (hour: 22, minute: 22),
  ]);

  const NotificationSchedule(this.times);

  /// Local times of day, in order.
  final List<TimeOfDaySlot> times;

  /// Whether this schedule has the times of [other].
  bool includes(NotificationSchedule other) => this == other || this == both;

  /// This schedule with [option], either [angelTimes] or [hourly], turned on or
  /// off. Null if that would leave no schedule on.
  NotificationSchedule? withOption(
    NotificationSchedule option, {
    required bool on,
  }) {
    if (includes(option) == on) return this;
    if (on) return both;
    if (this != both) return null;
    return option == angelTimes ? hourly : angelTimes;
  }

  /// The next [count] times after [now] in [location], as UTC instants.
  List<DateTime> upcoming({
    required DateTime now,
    required tz.Location location,
    required int count,
  }) {
    final today = tz.TZDateTime.from(now, location);
    final result = <DateTime>[];
    for (var day = 0; result.length < count; day++) {
      for (final time in times) {
        final at = tz.TZDateTime(
          location,
          today.year,
          today.month,
          today.day + day,
          time.hour,
          time.minute,
        );
        if (at.isAfter(now) && result.length < count) {
          result.add(
            DateTime.fromMillisecondsSinceEpoch(
              at.millisecondsSinceEpoch,
              isUtc: true,
            ),
          );
        }
      }
    }
    return result;
  }
}
