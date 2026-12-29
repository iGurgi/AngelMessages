import 'package:angel_messages/features/background/application/background_refresh.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stores new messages and fills the queue', () async {
    final app = TestApp(api: FakeMessageApi(() => [testMessage('new')]));
    addTearDown(app.close);
    await runBackgroundRefresh(app.container);
    final messages = app.container.read(messageRepositoryProvider);
    expect(await messages.find('new'), isNotNull);
    expect(app.gateway.pending, hasLength(60));
  });

  test('a failed sync still fills the queue', () async {
    final app = TestApp(api: FakeMessageApi.offline());
    addTearDown(app.close);
    await runBackgroundRefresh(app.container);
    expect(app.gateway.pending, hasLength(60));
  });
}
