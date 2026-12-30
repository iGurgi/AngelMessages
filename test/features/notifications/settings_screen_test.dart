import 'dart:ui' show CheckedState;

import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/notifications/presentation/settings_screen.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

void main() {
  Future<TestApp> show(
    WidgetTester tester, {
    FakeNotificationGateway? gateway,
    bool use24Hour = false,
    double textScale = 1,
  }) async {
    final app = TestApp(gateway: gateway);
    addTearDown(app.close);
    tester.platformDispatcher
      ..alwaysUse24HourFormatTestValue = use24Hour
      ..textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Runs before the framework checks for leftover timers.
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    return app;
  }

  RoundedRectangleBorder shapeOf(WidgetTester tester, String title) =>
      tester
              .widget<ListTile>(
                find.ancestor(
                  of: find.text(title),
                  matching: find.byType(ListTile),
                ),
              )
              .shape!
          as RoundedRectangleBorder;

  void expectSelected(
    WidgetTester tester, {
    required bool angelTimes,
    required bool hourly,
  }) {
    for (final (title, selected) in [
      ('Angel times', angelTimes),
      ('Every hour', hourly),
    ]) {
      final tile = find.ancestor(
        of: find.text(title),
        matching: find.byType(CheckboxListTile),
      );
      expect(tester.widget<CheckboxListTile>(tile).value, selected);
      expect(shapeOf(tester, title).side.color.a, selected ? 1 : 0);
      expect(
        tester.widget<Text>(find.text(title)).style?.fontWeight,
        selected ? FontWeight.w700 : null,
      );
    }
  }

  Future<String> stored(TestApp app) async =>
      (await app.container.read(settingsRepositoryProvider).load())
          .schedule
          .name;

  const keepOne =
      'Keep at least one schedule on. To stop messages, turn off '
      'notifications.';

  testWidgets('either schedule or both can be selected', (tester) async {
    final app = await show(tester);
    expectSelected(tester, angelTimes: true, hourly: false);
    final position = tester.getTopLeft(find.text('Every hour'));

    await tester.tap(find.text('Every hour'));
    await tester.pumpAndSettle();
    expectSelected(tester, angelTimes: true, hourly: true);
    expect(tester.getTopLeft(find.text('Every hour')), position);
    expect(await stored(app), 'both');

    await tester.tap(find.text('Angel times'));
    await tester.pumpAndSettle();
    expectSelected(tester, angelTimes: false, hourly: true);
    expect(await stored(app), 'hourly');
    expect(find.text(keepOne), findsNothing);
  });

  testWidgets('the last schedule stays on and says why', (tester) async {
    final app = await show(tester);
    await tester.tap(find.text('Angel times'));
    await tester.pumpAndSettle();
    expect(find.text(keepOne), findsOneWidget);
    expectSelected(tester, angelTimes: true, hourly: false);
    expect(await stored(app), 'angelTimes');

    // The message no longer applies once another schedule is on.
    await tester.tap(find.text('Every hour'));
    await tester.pumpAndSettle();
    expect(find.text(keepOne), findsNothing);
    expectSelected(tester, angelTimes: true, hourly: true);
  });

  testWidgets('quick taps build on each other', (tester) async {
    final app = await show(tester);
    await tester.tap(find.text('Every hour'));
    // One frame, before the queue is refilled.
    await tester.pump();
    await tester.tap(find.text('Angel times'));
    await tester.pumpAndSettle();
    expectSelected(tester, angelTimes: false, hourly: true);
    expect(await stored(app), 'hourly');
    expect(find.text(keepOne), findsNothing);
  });

  testWidgets('a schedule that cannot be saved says so', (tester) async {
    const message = 'Your choice could not be saved. Please try again.';
    final app = await show(tester);
    await app.db.customStatement(
      'CREATE TRIGGER fail BEFORE UPDATE OF schedule ON app_settings '
      "BEGIN SELECT RAISE(ABORT, 'broken'); END",
    );
    await tester.tap(find.text('Every hour'));
    await tester.pumpAndSettle();
    expect(find.text(message), findsOneWidget);
    expectSelected(tester, angelTimes: true, hourly: false);
    expect(await stored(app), 'angelTimes');

    // Trying again works.
    await app.db.customStatement('DROP TRIGGER fail');
    await tester.tap(find.text('Every hour'));
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
    expectSelected(tester, angelTimes: true, hourly: true);
    expect(await stored(app), 'both');
  });

  testWidgets('times follow the 12- or 24-hour setting', (tester) async {
    await show(tester);
    expect(find.text('1:11 PM'), findsOneWidget);
    expect(find.text('On the hour, 8:00 AM to 10:00 PM'), findsOneWidget);

    await show(tester, use24Hour: true);
    expect(find.text('13:11'), findsOneWidget);
    expect(find.text('On the hour, 08:00 to 22:00'), findsOneWidget);
  });

  testWidgets('time chips wrap at large text sizes', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester, textScale: 3);
    final first = tester.getRect(find.text('11:11 AM'));
    final second = tester.getRect(find.text('12:12 PM'));
    expect(second.top, greaterThanOrEqualTo(first.bottom));
    expect(second.right, lessThan(320));
  });

  testWidgets('screen readers get each schedule and theme as one option', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    final options = <SemanticsNode>[];
    void visit(SemanticsNode node) {
      // Merged nodes are part of their parent, not separate stops.
      if (node.isMergedIntoParent) return;
      if (node.getSemanticsData().flagsCollection.isChecked != .none) {
        options.add(node);
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(SettingsScreen)));
    expect(options.map((node) => node.getSemanticsData().label), [
      'Angel times\n11:11 AM\n12:12 PM\n1:11 PM\n2:22 PM\n3:33 PM\n4:44 PM\n'
          '5:55 PM\n10:22 PM',
      'Every hour\nOn the hour, 8:00 AM to 10:00 PM',
      'Same as device',
      'Light',
      'Dark',
    ]);
    expect(
      options.map((node) => node.getSemanticsData().flagsCollection.isChecked),
      [
        CheckedState.isTrue,
        CheckedState.isFalse,
        CheckedState.isTrue,
        CheckedState.isFalse,
        CheckedState.isFalse,
      ],
    );
    // Announced as radio buttons, of which one can be selected.
    expect(
      options.map(
        (node) =>
            node.getSemanticsData().flagsCollection.isInMutuallyExclusiveGroup,
      ),
      [false, false, true, true, true],
    );
    semantics.dispose();
  });

  testWidgets('the theme options fit a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester, textScale: 3);
    for (final title in ['Same as device', 'Light', 'Dark']) {
      await tester.scrollUntilVisible(find.text(title), 100);
      expect(tester.getRect(find.text(title)).right, lessThan(320));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the notification dialogs fit a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final gateway = FakeNotificationGateway(enabled: false, exact: false);
    final app = await show(tester, gateway: gateway, textScale: 2);
    // Without a message, filling the queue would wait for the asset bundle.
    await app.container.read(messageRepositoryProvider).saveMessages([
      testMessage('a'),
    ]);
    await tester.scrollUntilVisible(find.text('Notifications are off'), 100);
    await tester.ensureVisible(find.text('Notifications are off'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications are off'));
    for (final (title, confirm) in [
      ('Messages at meaningful times', 'Continue'),
      ('Arrive right on time', 'Open settings'),
    ]) {
      // The second dialog opens only after the queue is filled.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(confirm));
    }
    await tester.pumpAndSettle();
    expect(gateway.permissionRequests, 1);
    expect(gateway.exactRequests, 1);
  }, variant: const TargetPlatformVariant({.android, .iOS}));

  testWidgets('every notification state is shown in a card', (tester) async {
    for (final (enabled, exact, title, subtitle) in [
      (true, true, 'Notifications are on', 'Tap to open system settings'),
      (true, false, 'Messages may arrive late', 'Tap to allow exact timing'),
      (false, true, 'Notifications are off', 'Tap to turn them on'),
    ]) {
      final gateway = FakeNotificationGateway(enabled: enabled, exact: exact);
      await show(tester, gateway: gateway);
      for (final text in [title, subtitle]) {
        expect(
          find.descendant(of: find.byType(Card), matching: find.text(text)),
          findsOneWidget,
        );
      }
      if (!exact) {
        await tester.tap(find.text(title));
        expect(gateway.exactRequests, 1);
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
