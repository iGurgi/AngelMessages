import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:angel_messages/core/database/app_database.dart';
import 'package:angel_messages/core/database/database_provider.dart';
import 'package:angel_messages/core/time/clock.dart';
import 'package:angel_messages/core/time/device_location.dart';
import 'package:angel_messages/features/home_widget/application/widget_updater.dart';
import 'package:angel_messages/features/home_widget/data/widget_gateway.dart';
import 'package:angel_messages/features/home_widget/domain/widget_message.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/data/message_api.dart';
import 'package:angel_messages/features/messages/data/message_sharer.dart';
import 'package:angel_messages/features/messages/domain/message.dart';
import 'package:angel_messages/features/messages/domain/message_picker.dart';
import 'package:angel_messages/features/messages/domain/message_theme.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/notifications/data/notification_gateway.dart';
import 'package:angel_messages/features/notifications/domain/notification_status.dart';
import 'package:angel_messages/features/notifications/domain/scheduled_notification.dart';
import 'package:angel_messages/features/plus/application/plus_purchases.dart';
import 'package:angel_messages/features/plus/data/store_gateway.dart';
import 'package:angel_messages/features/plus/domain/store_purchase.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

Message testMessage(String id, {String? title, MessageTheme? theme}) => Message(
  id: id,
  title: title ?? 'Title $id',
  body: 'Body $id',
  updatedAt: DateTime.utc(2026),
  theme: theme,
);

class FakeNotificationGateway implements NotificationGateway {
  FakeNotificationGateway({this.enabled = true, this.exact = true});

  bool enabled;
  bool exact;

  /// What the user answers when asked for permission.
  bool grantsPermission = true;

  bool failNextStatus = false;

  final Map<int, ScheduledNotification> pending = {};
  int maxPendingSeen = 0;
  bool? lastExact;
  int permissionRequests = 0;
  int exactRequests = 0;
  int settingsOpened = 0;

  List<ScheduledNotification> get queue =>
      pending.values.toList()..sort((a, b) => a.at.compareTo(b.at));

  @override
  Future<void> initialize({NotificationTapHandler? onTap}) async {}

  @override
  Future<({String? messageId})?> launchNotification() async => null;

  @override
  Future<NotificationStatus> status() async {
    if (failNextStatus) {
      failNextStatus = false;
      throw Exception('Notification service unavailable');
    }
    return NotificationStatus(enabled: enabled, exact: exact);
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return enabled = grantsPermission;
  }

  @override
  Future<void> requestExactTiming() async => exactRequests++;

  @override
  Future<void> openSystemSettings() async => settingsOpened++;

  @override
  Future<Set<int>> pendingIds() async => pending.keys.toSet();

  @override
  Future<void> cancel(int id) async => pending.remove(id);

  @override
  Future<void> schedule(
    ScheduledNotification notification, {
    required bool exact,
  }) async {
    lastExact = exact;
    pending[notification.id] = notification;
    maxPendingSeen = max(maxPendingSeen, pending.length);
  }
}

class FakeMessageApi implements MessageApi {
  FakeMessageApi(this.respond);

  factory FakeMessageApi.offline() => FakeMessageApi(
    () => throw DioException.connectionError(
      requestOptions: RequestOptions(),
      reason: 'offline',
    ),
  );

  FutureOr<List<Message>> Function() respond;
  int calls = 0;

  @override
  Future<List<Message>> fetchMessages() async {
    calls++;
    return respond();
  }
}

class FakeMessageSharer implements MessageSharer {
  final List<({Message message, Rect? origin})> shared = [];

  bool fails = false;

  @override
  Future<void> share(Message message, {Rect? origin}) async {
    shared.add((message: message, origin: origin));
    if (fails) throw Exception('No share sheet');
  }
}

class FakeWidgetGateway implements WidgetGateway {
  /// What the widgets were told to show, or null if nothing was sent yet.
  List<WidgetMessage>? shown;
  bool fails = false;

  @override
  Future<void> show(List<WidgetMessage> messages) async {
    if (fails) throw Exception('No widgets');
    shown = messages;
  }

  @override
  Future<WidgetTap?> launchTap() async => null;

  @override
  Stream<WidgetTap> get taps => const Stream.empty();
}

class FakeStoreGateway implements StoreGateway {
  final _updates = StreamController<StorePurchase>.broadcast();

  /// What the store lists when asked.
  List<StorePurchase> known = [];
  bool offline = false;

  @override
  bool listsPending = true;

  /// How the store answers. Tests can replace these to fail or to answer later.
  late Future<String> Function() onLoadPrice = () async => _online('€4.99');
  late Future<void> Function() onBuy = () async => _online(null);
  late Future<List<StorePurchase>> Function() onPurchases = () async =>
      _online(known);
  late Future<List<StorePurchase>> Function() onRestore = () async =>
      _online(known);

  int restores = 0;

  T _online<T>(T value) =>
      offline ? throw const StoreUnavailableException('offline') : value;

  /// Reports a purchase the way a store does, outside of any call.
  void report(StorePurchase purchase) => _updates.add(purchase);

  @override
  Stream<StorePurchase> get updates => _updates.stream;

  @override
  Future<String> loadPrice() => onLoadPrice();

  @override
  Future<void> buy() => onBuy();

  @override
  Future<List<StorePurchase>> purchases() => onPurchases();

  @override
  Future<List<StorePurchase>> restore() {
    restores++;
    return onRestore();
  }
}

/// The app's providers with an in-memory database and a clock tests control.
class TestApp {
  TestApp({
    AppDatabase? database,
    FakeNotificationGateway? gateway,
    this.api,
    DateTime? now,
    String zone = 'Europe/Berlin',
  }) : db = database ?? memoryDatabase(),
       gateway = gateway ?? FakeNotificationGateway(),
       now = now ?? DateTime.utc(2026, 6, 1, 6) {
    tz_data.initializeTimeZones();
    location = tz.getLocation(zone);
  }

  final AppDatabase db;
  final FakeNotificationGateway gateway;
  final MessageApi? api;
  final sharer = FakeMessageSharer();
  final store = FakeStoreGateway();
  final widgets = FakeWidgetGateway();
  DateTime now;
  late tz.Location location;

  late final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      notificationGatewayProvider.overrideWithValue(gateway),
      messageApiProvider.overrideWithValue(api),
      messageSharerProvider.overrideWithValue(sharer),
      storeGatewayProvider.overrideWithValue(store),
      widgetGatewayProvider.overrideWithValue(widgets),
      messagePickerProvider.overrideWithValue(MessagePicker(Random(1))),
      clockProvider.overrideWithValue(() => now),
      locationResolverProvider.overrideWithValue(() async => location),
    ],
  );

  Future<void> close() async {
    container.dispose();
    await db.close();
  }
}

AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      // The default uses timers, which never fire once a widget test has ended.
      closeStreamsSynchronously: true,
    ),
  );
}
