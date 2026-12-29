/// A notification to hand to the operating system.
class ScheduledNotification {
  const ScheduledNotification({
    required this.at,
    required this.title,
    required this.body,
    this.messageId,
  });

  /// When to deliver it, in UTC.
  final DateTime at;
  final String title;
  final String body;

  /// The message to open, or null to open the Today screen.
  final String? messageId;

  /// Derived from the time, so scheduling the same slot again replaces the
  /// earlier notification instead of adding a second one.
  int get id => at.millisecondsSinceEpoch ~/ Duration.millisecondsPerMinute;
}
