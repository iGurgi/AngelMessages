import 'dart:convert';
import 'dart:io';

import 'package:angel_messages/features/home_widget/data/widget_gateway.dart';
import 'package:angel_messages/features/home_widget/domain/widget_message.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('home_widget');
  const gateway = HomeWidgetGateway();

  final from = DateTime.utc(2026, 6, 1, 9, 11);
  final messages = [
    WidgetMessage(
      from: from,
      title: 'Title',
      body: 'Body “ä”',
      tap: (messageId: 'a'),
    ),
  ];

  test(
    'saves the messages, updates the widgets and schedules changes',
    () async {
      final calls = <MethodCall>[];
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) {
        calls.add(call);
        return Future.value(true);
      });
      addTearDown(
        () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await gateway.show(messages);

      expect(
        [for (final call in calls) call.method],
        ['saveWidgetData', 'updateWidget', 'scheduleWidgetUpdates'],
      );
      final [save, _, schedule] = [
        for (final call in calls) call.arguments as Map<Object?, Object?>,
      ];
      expect(save['id'], HomeWidgetGateway.dataKey);
      expect(save['appGroupId'], HomeWidgetGateway.appGroup);
      expect(jsonDecode(save['data']! as String), [
        {
          'from': from.millisecondsSinceEpoch,
          'title': 'Title',
          'body': 'Body “ä”',
          'link': 'angelmessages://message?homeWidget=1&id=a',
        },
      ]);
      expect(schedule['updateTimes'], [from.millisecondsSinceEpoch]);
    },
  );

  test('links lead back to what was shown', () {
    for (final id in ['starter-1', 'b/ä ?&+=%', null]) {
      final link = Uri.parse('${encodeWidgetLink((messageId: id))}');
      expect(link.queryParameters, contains('homeWidget'));
      expect(decodeWidgetLink(link), (messageId: id));
    }
    // From a widget that has no messages yet, which only opens the app.
    expect(decodeWidgetLink(Uri.parse('angelmessages://open')), isNull);
    expect(decodeWidgetLink(Uri()), isNull);
  });

  test('the native widgets use the same names', () {
    String read(String path) => File(path).readAsStringSync();
    const key = '"${HomeWidgetGateway.dataKey}"';
    final swift = read('ios/MessageWidget/MessageWidget.swift');
    expect(swift, contains(key));
    expect(swift, contains('kind: "MessageWidget"'));
    for (final file in [
      swift,
      read('ios/MessageWidget/MessageWidget.entitlements'),
      read('ios/Runner/Runner.entitlements'),
    ]) {
      expect(file, contains(HomeWidgetGateway.appGroup));
    }
    const android = 'android/app/src/main';
    expect(
      read('$android/kotlin/com/iGurgi/angel_messages/MessageWidget.kt'),
      contains(key),
    );
    expect(
      read('$android/AndroidManifest.xml'),
      contains('android:name=".MessageWidgetReceiver"'),
    );
  });
}
