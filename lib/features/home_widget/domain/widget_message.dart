/// What to open after a tap on a widget: a message, or the Plus screen if
/// [messageId] is null.
typedef WidgetTap = ({String? messageId});

/// Something a widget shows from [from] until the next one starts.
class WidgetMessage {
  const WidgetMessage({
    required this.from,
    required this.title,
    required this.body,
    required this.tap,
  });

  final DateTime from;
  final String title;
  final String body;
  final WidgetTap tap;
}
