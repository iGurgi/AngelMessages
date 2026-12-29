/// What the operating system currently allows.
class NotificationStatus {
  const NotificationStatus({required this.enabled, required this.exact});

  final bool enabled;

  /// Whether notifications can arrive exactly on time. Android asks for this
  /// separately; on iOS it is always true.
  final bool exact;
}
