import 'package:timezone/timezone.dart' as tz;

/// A local time of day.
typedef TimeOfDaySlot = ({int hour, int minute});

/// A daily period without messages, which may run past midnight.
class QuietHours {
  const QuietHours({required this.start, required this.end});

  /// The first quiet time.
  final TimeOfDaySlot start;

  /// The first time that is no longer quiet.
  final TimeOfDaySlot end;

  bool contains(TimeOfDaySlot time) {
    final (at, from, until) = (_minutes(time), _minutes(start), _minutes(end));
    return from <= until ? at >= from && at < until : at >= from || at < until;
  }

  @override
  bool operator ==(Object other) =>
      other is QuietHours && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

int _minutes(TimeOfDaySlot time) => time.hour * 60 + time.minute;

/// [times] in order and without duplicates.
List<TimeOfDaySlot> sortedTimes(Iterable<TimeOfDaySlot> times) =>
    times.toSet().toList()..sort((a, b) => _minutes(a).compareTo(_minutes(b)));

/// The next [count] of the daily [times] after [now] in [location], as UTC
/// instants. Empty if there are no [times].
///
/// A time that the clocks skip when daylight saving starts is left out that
/// day. One that happens twice when it ends is used once.
List<DateTime> upcomingTimes(
  Iterable<TimeOfDaySlot> times, {
  required DateTime now,
  required tz.Location location,
  required int count,
}) {
  final daily = sortedTimes(times);
  final result = <DateTime>[];
  if (daily.isEmpty) return result;
  final today = tz.TZDateTime.from(now, location);
  for (var day = 0; result.length < count; day++) {
    for (final time in daily) {
      final at = tz.TZDateTime(
        location,
        today.year,
        today.month,
        today.day + day,
        time.hour,
        time.minute,
      );
      if (at.hour != time.hour || at.minute != time.minute) continue;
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
