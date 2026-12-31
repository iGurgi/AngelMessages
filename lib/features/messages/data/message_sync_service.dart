import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../../core/time/clock.dart';
import '../../notifications/data/settings_repository.dart';
import '../domain/message_sync_result.dart';
import 'message_api.dart';
import 'message_repository.dart';

typedef ErrorLogger = void Function(Object error, StackTrace stackTrace);

/// Downloads new messages and stores them.
class MessageSyncService {
  MessageSyncService({
    required this._api,
    required this._messages,
    required this._settings,
    required this._clock,
    this._logError = _log,
  });

  static const interval = Duration(hours: 24);

  /// Null when the app was built without an API address.
  final MessageApi? _api;
  final MessageRepository _messages;
  final SettingsRepository _settings;
  final Clock _clock;
  final ErrorLogger _logError;

  Future<MessageSyncResult>? _running;

  /// Syncs if the last success was over [interval] ago.
  Future<MessageSyncResult> syncIfDue() async {
    final last = (await _settings.load()).lastSyncedAt;
    // A last sync in the future means the device clock was changed.
    final age = last == null ? null : _clock().difference(last);
    if (age != null && !age.isNegative && age <= interval) {
      return const SyncNotDue();
    }
    return sync();
  }

  /// Syncs now, or joins the sync that is already running. Never throws: the
  /// stored messages keep working, and the next sync tries again.
  Future<MessageSyncResult> sync() =>
      _running ??= _sync().whenComplete(() => _running = null);

  Future<MessageSyncResult> _sync() async {
    final api = _api;
    if (api == null) return const SyncNotConfigured();
    try {
      final messages = await api.fetchMessages();
      final newMessages = await _messages.saveMessages(messages);
      await _settings.recordSync(_clock());
      return MessagesUpdated(newMessages: newMessages);
    } catch (error, stackTrace) {
      // Includes the TypeErrors that generated JSON code throws.
      if (_isOffline(error)) return const SyncOffline();
      if (!_isSlowServer(error)) _logError(error, stackTrace);
      return const SyncFailed();
    }
  }

  static bool _isOffline(Object error) =>
      error is DioException &&
      switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout => true,
        _ => false,
      };

  /// Whether the device connected, but the server took too long.
  static bool _isSlowServer(Object error) =>
      error is DioException &&
      switch (error.type) {
        DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout => true,
        _ => false,
      };

  static void _log(Object error, StackTrace stackTrace) => developer.log(
    'Message sync failed',
    name: 'message_sync',
    level: 1000,
    error: error,
    stackTrace: stackTrace,
  );
}
