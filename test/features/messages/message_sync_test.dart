import 'dart:convert';
import 'dart:typed_data';

import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/data/message_api.dart';
import 'package:angel_messages/features/messages/data/message_repository.dart';
import 'package:angel_messages/features/messages/data/message_sync_service.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

/// Answers every request with a fixed response, or fails to connect.
class _Adapter implements HttpClientAdapter {
  int status = 200;
  String body = '[]';
  bool offline = false;
  final requests = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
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
    expect(await sync.syncIfDue(), isTrue);
    expect(adapter.requests, [Uri.parse('https://example.com/v1/messages')]);
    expect((await messages.find('a'))!.title, 'Updated');
    expect(await messages.find('b'), testMessage('b'));
    expect(errors, isEmpty);
  });

  test('syncs again only after 24 hours', () async {
    expect(await sync.syncIfDue(), isTrue);
    app.now = app.now.add(const Duration(hours: 24));
    expect(await sync.syncIfDue(), isFalse);
    app.now = app.now.add(const Duration(seconds: 1));
    expect(await sync.syncIfDue(), isTrue);
  });

  test('being offline is silent and retried', () async {
    adapter.offline = true;
    expect(await sync.syncIfDue(), isFalse);
    await expectUntouched();
    expect(errors, isEmpty);
    adapter.offline = false;
    expect(await sync.syncIfDue(), isTrue);
  });

  test('a server error is logged', () async {
    adapter.status = 500;
    expect(await sync.sync(), isFalse);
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
      expect(await sync.sync(), isFalse);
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
