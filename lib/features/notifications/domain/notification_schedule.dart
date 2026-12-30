import 'message_times.dart';

/// The free schedules a user can choose from. The names are stored in the
/// database.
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
  ]),

  /// Neither, for Plus owners who only use their own times.
  none([]);

  const NotificationSchedule(this.times);

  /// Local times of day, in order.
  final List<TimeOfDaySlot> times;

  /// Whether this schedule has the times of [option], either [angelTimes] or
  /// [hourly].
  bool includes(NotificationSchedule option) => this == option || this == both;

  /// This schedule with [option], either [angelTimes] or [hourly], turned on or
  /// off.
  NotificationSchedule withOption(
    NotificationSchedule option, {
    required bool on,
  }) {
    if (includes(option) == on) return this;
    if (on) return this == none ? option : both;
    if (this != both) return none;
    return option == angelTimes ? hourly : angelTimes;
  }
}
