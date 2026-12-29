import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/device_location.dart';
import '../../messages/application/message_providers.dart';
import '../data/notification_gateway.dart';
import '../data/settings_repository.dart';
import '../domain/notification_status.dart';
import '../domain/user_settings.dart';
import 'notification_planner.dart';

part 'notification_providers.g.dart';

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
NotificationGateway notificationGateway(Ref ref) => LocalNotificationGateway();

@Riverpod(keepAlive: true)
NotificationPlanner notificationPlanner(Ref ref) => NotificationPlanner(
  db: ref.watch(appDatabaseProvider),
  messages: ref.watch(messageRepositoryProvider),
  settings: ref.watch(settingsRepositoryProvider),
  gateway: ref.watch(notificationGatewayProvider),
  picker: ref.watch(messagePickerProvider),
  clock: ref.watch(clockProvider),
  resolveLocation: ref.watch(locationResolverProvider),
);

@riverpod
Future<UserSettings> settings(Ref ref) =>
    ref.watch(settingsRepositoryProvider).load();

@riverpod
Future<NotificationStatus> notificationStatus(Ref ref) =>
    ref.watch(notificationGatewayProvider).status();
