import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/notification_status.dart';
import '../domain/scheduled_notification.dart';

/// Called with the id of the message to open, or null for the Today screen.
typedef NotificationTapHandler = void Function(String? messageId);

/// The parts of the operating system's notification service the app uses.
abstract interface class NotificationGateway {
  Future<void> initialize({NotificationTapHandler? onTap});

  /// Details of the notification that launched the app, or null if it was
  /// opened another way.
  Future<({String? messageId})?> launchNotification();

  Future<NotificationStatus> status();

  /// Shows the system permission prompt and returns whether it was granted.
  Future<bool> requestPermission();

  /// Opens the Android settings page for exact timing.
  Future<void> requestExactTiming();

  Future<void> openSystemSettings();

  Future<Set<int>> pendingIds();

  Future<void> cancel(int id);

  Future<void> schedule(
    ScheduledNotification notification, {
    required bool exact,
  });
}

class LocalNotificationGateway implements NotificationGateway {
  LocalNotificationGateway([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'messages',
      'Angel messages',
      channelDescription: 'Inspirational messages at your chosen times',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
    ),
    iOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      defaultTargetPlatform == TargetPlatform.android
      ? _plugin.resolvePlatformSpecificImplementation()
      : null;

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? _plugin.resolvePlatformSpecificImplementation()
      : null;

  @override
  Future<void> initialize({NotificationTapHandler? onTap}) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          // The app explains notifications before it asks.
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: onTap == null
          ? null
          : (response) => onTap(_messageId(response.payload)),
    );
  }

  @override
  Future<({String? messageId})?> launchNotification() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return (messageId: _messageId(details.notificationResponse?.payload));
  }

  @override
  Future<NotificationStatus> status() async {
    if (_android case final android?) {
      return NotificationStatus(
        enabled: await android.areNotificationsEnabled() ?? false,
        exact: await android.canScheduleExactNotifications() ?? false,
      );
    }
    final permissions = await _ios?.checkPermissions();
    return NotificationStatus(
      enabled: permissions?.isEnabled ?? false,
      exact: true,
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (_android case final android?) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> requestExactTiming() async {
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> openSystemSettings() async {
    await _android?.openAppNotificationSettings();
    await _ios?.openAppNotificationSettings();
  }

  @override
  Future<Set<int>> pendingIds() async {
    final pending = await _plugin.pendingNotificationRequests();
    return {for (final request in pending) request.id};
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> schedule(
    ScheduledNotification notification, {
    required bool exact,
  }) {
    return _plugin.zonedSchedule(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.messageId ?? '',
      // The planner has already applied the device's time zone.
      scheduledDate: tz.TZDateTime.from(notification.at, tz.UTC),
      notificationDetails: _details,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static String? _messageId(String? payload) =>
      payload == null || payload.isEmpty ? null : payload;
}
