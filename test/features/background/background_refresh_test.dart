import 'package:angel_messages/features/background/application/background_refresh.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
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

  test('uses custom times only while Plus is owned', () async {
    final app = TestApp(api: FakeMessageApi(() => [testMessage('new')]));
    addTearDown(app.close);
    final settings = app.container.read(settingsRepositoryProvider);
    await settings.setPlusOwned(true);
    await settings.changeCustomTimes(add: (hour: 3, minute: 33));
    await settings.setSchedule(.none);
    Set<int> minutes() => {for (final n in app.gateway.queue) n.at.minute};

    await runBackgroundRefresh(app.container);
    expect(minutes(), {33});

    await settings.setPlusOwned(false);
    await runBackgroundRefresh(app.container);
    expect(minutes(), {11, 12, 22, 33, 44, 55});
    expect(app.gateway.pending, hasLength(60));
    expect((await settings.load()).customTimes, hasLength(1));
  });
}
