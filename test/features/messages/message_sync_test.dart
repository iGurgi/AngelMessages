import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/data/message_api.dart';
import 'package:angel_messages/features/messages/data/message_repository.dart';
import 'package:angel_messages/features/messages/data/message_sync_service.dart';
import 'package:angel_messages/features/messages/domain/message_sync_result.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

/// Answers every request with a fixed response, or fails to connect.
class _Adapter implements HttpClientAdapter {
  int status = 200;
  String body = '[]';
  bool offline = false;

  /// The timeout to fail with, if any.
  DioExceptionType? timeout;

  /// Holds back responses until it completes.
  Completer<void>? gate;
  final requests = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    await gate?.future;
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    if (timeout case final type?) {
      throw DioException(requestOptions: options, type: type);
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Matcher updated(int newMessages) => isA<MessagesUpdated>().having(
  (result) => result.newMessages,
  'newMessages',
  newMessages,
);

void main() {
  late TestApp app;
  late MessageRepository messages;
  late MessageSyncService sync;
  late _Adapter adapter;
  late List<Object> errors;

  setUp(() async {
    app = TestApp();
    messages = app.container.read(messageRepositoryProvider);
    adapter = _Adapter();
    errors = [];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/v1'))
      ..httpClientAdapter = adapter;
    sync = MessageSyncService(
      api: MessageApi(dio),
      messages: messages,
      settings: app.container.read(settingsRepositoryProvider),
      clock: () => app.now,
      logError: (error, _) => errors.add(error),
    );
    await messages.saveMessages([testMessage('a')]);
  });
  tearDown(() => app.close());

  Future<void> expectUntouched() async {
    expect(await messages.shownStates(), hasLength(1));
    expect(await messages.find('a'), testMessage('a'));
  }

  test('stores the messages from the API', () async {
    adapter.body = jsonEncode([
      testMessage('a', title: 'Updated'),
      testMessage('b'),
    ]);
    expect(await sync.syncIfDue(), updated(1));
    expect(adapter.requests, [Uri.parse('https://example.com/v1/messages')]);
    expect((await messages.find('a'))!.title, 'Updated');
    expect(await messages.find('b'), testMessage('b'));
    expect(errors, isEmpty);
  });

  test('keeps favorites and shows their new text', () async {
    final savedAt = DateTime.utc(2026, 5);
    await messages.saveFavorite('a', savedAt);
    adapter.body = jsonEncode([
      testMessage('a', title: 'Updated'),
      testMessage('b'),
    ]);
    expect(await sync.sync(), updated(1));
    final favorite = (await messages.watchFavorites().first).single;
    expect(favorite.message, testMessage('a', title: 'Updated'));
    expect(favorite.savedAt.isAtSameMomentAs(savedAt), isTrue);
  });

  test('syncs again only after 24 hours', () async {
    expect(await sync.syncIfDue(), updated(0));
    app.now = app.now.add(const Duration(hours: 24));
    expect(await sync.syncIfDue(), isA<SyncNotDue>());
    app.now = app.now.add(const Duration(seconds: 1));
    expect(await sync.syncIfDue(), updated(0));
  });

  test('a manual sync ignores the 24-hour wait', () async {
    expect(await sync.syncIfDue(), updated(0));
    expect(await sync.sync(), updated(0));
    expect(adapter.requests, hasLength(2));
  });

  test('calls during a download share it', () async {
    adapter
      ..body = jsonEncode([testMessage('b')])
      ..gate = Completer();
    final automatic = sync.syncIfDue();
    while (adapter.requests.isEmpty) {
      await Future<void>.delayed(Duration.zero);
    }
    final others = [sync.sync(), sync.syncIfDue()];
    await Future<void>.delayed(const Duration(milliseconds: 20));
    adapter.gate!.complete();
    expect(await automatic, updated(1));
    expect(await Future.wait(others), everyElement(updated(1)));
    expect(adapter.requests, hasLength(1));

    // The next call downloads again.
    expect(await sync.sync(), updated(0));
    expect(adapter.requests, hasLength(2));
  });

  test('a shared download that fails can be tried again', () async {
    adapter.offline = true;
    expect(
      await Future.wait([sync.sync(), sync.sync()]),
      everyElement(isA<SyncOffline>()),
    );
    expect(adapter.requests, hasLength(1));
    adapter.offline = false;
    expect(await sync.sync(), updated(0));
  });

  test('a build without an address says so', () async {
    final service = app.container.read(messageSyncServiceProvider);
    expect(await service.sync(), isA<SyncNotConfigured>());
    final settings = app.container.read(settingsRepositoryProvider);
    expect((await settings.load()).lastSyncedAt, isNull);
  });

  test('being offline is silent and retried', () async {
    adapter.offline = true;
    expect(await sync.syncIfDue(), isA<SyncOffline>());
    await expectUntouched();
    expect(errors, isEmpty);
    adapter.offline = false;
    expect(await sync.syncIfDue(), updated(0));
  });

  test('being unable to connect in time counts as offline', () async {
    adapter.timeout = DioExceptionType.connectionTimeout;
    expect(await sync.sync(), isA<SyncOffline>());
    expect(errors, isEmpty);
  });

  for (final type in [
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
  ]) {
    test('a slow server is a silent failure: ${type.name}', () async {
      adapter.timeout = type;
      expect(await sync.syncIfDue(), isA<SyncFailed>());
      await expectUntouched();
      expect(errors, isEmpty);
      adapter.timeout = null;
      expect(await sync.syncIfDue(), updated(0));
    });
  }

  test('a server error is logged', () async {
    adapter.status = 500;
    expect(await sync.sync(), isA<SyncFailed>());
    await expectUntouched();
    expect(errors, hasLength(1));
  });

  for (final (name, body) in [
    ('invalid JSON', '[{"id":'),
    ('an object instead of a list', '{"messages": []}'),
    ('an empty response', ''),
    (
      'one incomplete message',
      '[{"id":"b","title":"t","body":"b","updatedAt":"2026-01-01T00:00:00Z"},'
          '{"id":"c"}]',
    ),
  ]) {
    test('malformed data is logged: $name', () async {
      adapter.body = body;
      expect(await sync.sync(), isA<SyncFailed>());
      await expectUntouched();
      expect(errors, hasLength(1));
    });
  }

  test('only accepts HTTPS addresses', () {
    expect(
      () => MessageApi.forBaseUrl('http://example.com'),
      throwsArgumentError,
    );
    expect(() => MessageApi.forBaseUrl('example.com'), throwsArgumentError);
    expect(MessageApi.forBaseUrl('https://example.com/'), isNotNull);
  });
}
