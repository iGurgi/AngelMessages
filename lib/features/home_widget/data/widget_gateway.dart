import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import '../domain/widget_message.dart';

/// The parts of the operating system's widgets the app uses.
abstract interface class WidgetGateway {
  /// Replaces what the widgets show. [messages] are in order, and the last one
  /// stays until this is called again.
  Future<void> show(List<WidgetMessage> messages);

  /// The tap that launched the app, or null if it was opened another way.
  Future<WidgetTap?> launchTap();

  /// Taps while the app is running.
  Stream<WidgetTap> get taps;
}

/// Hands the messages to the native widgets as JSON, which they read in
/// `MessageWidget.kt` and `MessageWidget.swift`.
class HomeWidgetGateway implements WidgetGateway {
  const HomeWidgetGateway();

  /// Also listed in both entitlements files in `ios`.
  static const appGroup = 'group.com.iGurgi.angelMessages';
  static const dataKey = 'messages';
  static const _androidName = 'MessageWidgetReceiver';
  static const _iOSName = 'MessageWidget';

  @override
  Future<void> show(List<WidgetMessage> messages) async {
    await HomeWidget.saveWidgetData<String>(
      dataKey,
      encodeWidgetMessages(messages),
      appGroupId: appGroup,
    );
    await HomeWidget.updateWidget(androidName: _androidName, iOSName: _iOSName);
    // Only does something on Android. iOS gets the times as a timeline.
    await HomeWidget.scheduleWidgetUpdates([
      for (final message in messages) message.from,
    ], androidName: _androidName);
  }

  @override
  Future<WidgetTap?> launchTap() => HomeWidget.initialLaunch(decodeWidgetLink);

  @override
  Stream<WidgetTap> get taps => HomeWidget.widgetClicked
      .map((uri) => uri == null ? null : decodeWidgetLink(uri))
      .where((tap) => tap != null)
      .cast();
}

String encodeWidgetMessages(List<WidgetMessage> messages) => jsonEncode([
  for (final message in messages)
    {
      'from': message.from.millisecondsSinceEpoch,
      'title': message.title,
      'body': message.body,
      'link': '${encodeWidgetLink(message.tap)}',
    },
]);

/// On iOS, home_widget only reports links with a `homeWidget` parameter.
Uri encodeWidgetLink(WidgetTap tap) => Uri(
  scheme: 'angelmessages',
  host: tap.messageId == null ? 'plus' : 'message',
  queryParameters: {'homeWidget': '1', 'id': ?tap.messageId},
);

/// Null if it isn't a link from [encodeWidgetLink].
WidgetTap? decodeWidgetLink(Uri link) => switch (link.host) {
  'plus' => (messageId: null),
  'message' when link.queryParameters['id'] != null => (
    messageId: link.queryParameters['id'],
  ),
  _ => null,
};
