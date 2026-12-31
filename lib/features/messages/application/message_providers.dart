import 'dart:async';
import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/time/clock.dart';
import '../../home_widget/application/widget_updater.dart';
import '../../notifications/application/notification_providers.dart';
import '../data/message_api.dart';
import '../data/message_repository.dart';
import '../data/message_sharer.dart';
import '../data/message_sync_service.dart';
import '../domain/message.dart';
import '../domain/message_picker.dart';

part 'message_providers.g.dart';

@Riverpod(keepAlive: true)
MessagePicker messagePicker(Ref ref) => MessagePicker();

@Riverpod(keepAlive: true)
MessageRepository messageRepository(Ref ref) => MessageRepository(
  db: ref.watch(appDatabaseProvider),
  clock: ref.watch(clockProvider),
  picker: ref.watch(messagePickerProvider),
);

/// The API client, or null when the build has no usable address.
@Riverpod(keepAlive: true)
MessageApi? messageApi(Ref ref) {
  const baseUrl = String.fromEnvironment('MESSAGES_API_BASE_URL');
  if (baseUrl.isEmpty) {
    developer.log(
      'MESSAGES_API_BASE_URL is not set, so messages will not sync',
      name: 'message_sync',
    );
    return null;
  }
  try {
    return MessageApi.forBaseUrl(baseUrl);
  } on ArgumentError catch (error) {
    developer.log(
      'MESSAGES_API_BASE_URL is not usable, so messages will not sync',
      name: 'message_sync',
      level: 1000,
      error: error,
    );
    return null;
  }
}

@Riverpod(keepAlive: true)
MessageSyncService messageSyncService(Ref ref) => MessageSyncService(
  api: ref.watch(messageApiProvider),
  messages: ref.watch(messageRepositoryProvider),
  settings: ref.watch(settingsRepositoryProvider),
  clock: ref.watch(clockProvider),
);

@Riverpod(keepAlive: true)
MessageSharer messageSharer(Ref ref) => const SystemMessageSharer();

/// The message on the Today screen.
@riverpod
Future<Message?> currentMessage(Ref ref) =>
    ref.watch(messageRepositoryProvider).currentMessage();

/// Opens a message, which marks it as shown. That can make it the current one,
/// so Today and the widgets are updated too.
@riverpod
Future<Message?> openedMessage(Ref ref, String id) async {
  final widgets = ref.watch(widgetUpdaterProvider);
  final message = await ref.watch(messageRepositoryProvider).open(id);
  unawaited(widgets.update());
  if (ref.mounted) ref.invalidate(currentMessageProvider);
  return message;
}

/// Reads a favorite to show it in full, without marking it as shown.
@riverpod
Future<Message?> favoriteMessage(Ref ref, String id) =>
    ref.watch(messageRepositoryProvider).find(id);
