import 'dart:async';
import 'dart:ui' show CheckedState;

import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/domain/message.dart';
import 'package:angel_messages/features/notifications/application/app_refresher.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/notifications/domain/message_times.dart';
import 'package:angel_messages/features/notifications/domain/notification_schedule.dart';
import 'package:angel_messages/features/notifications/domain/user_settings.dart';
import 'package:angel_messages/features/notifications/presentation/customize_screen.dart';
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
    FakeMessageApi? api,
    bool use24Hour = false,
    double textScale = 1,
    Widget screen = const SettingsScreen(),
  }) async {
    final app = TestApp(gateway: gateway, api: api);
    addTearDown(app.close);
    tester.platformDispatcher
      ..alwaysUse24HourFormatTestValue = use24Hour
      ..textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: MaterialApp(theme: buildTheme(Brightness.light), home: screen),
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

  group('custom times and quiet hours', () {
    const early = (hour: 3, minute: 33);
    const night = QuietHours(
      start: (hour: 22, minute: 0),
      end: (hour: 7, minute: 0),
    );

    /// Shows Customize, or another [screen], to a Plus owner with these choices.
    Future<TestApp> showOwned(
      WidgetTester tester, {
      List<TimeOfDaySlot> times = const [],
      NotificationSchedule schedule = .angelTimes,
      QuietHours? quietHours,
      double textScale = 1,
      Widget screen = const CustomizeScreen(),
    }) async {
      final app = await show(tester, textScale: textScale, screen: screen);
      await app.container.read(messageRepositoryProvider).saveMessages([
        testMessage('a'),
      ]);
      final settings = app.container.read(settingsRepositoryProvider);
      await settings.setPlusOwned(true);
      for (final time in times) {
        await settings.changeCustomTimes(add: time);
      }
      await settings.setSchedule(schedule);
      await settings.setQuietHours(quietHours);
      app.container.invalidate(settingsProvider);
      await tester.pumpAndSettle();
      return app;
    }

    Future<UserSettings> saved(TestApp app) =>
        app.container.read(settingsRepositoryProvider).load();

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.scrollUntilVisible(finder, 100);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    /// Answers the open time picker. The screen uses the 12-hour clock.
    Future<void> pick(
      WidgetTester tester,
      String title,
      int hour,
      int minute,
      String period,
    ) async {
      expect(find.text(title), findsOneWidget);
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.first, '$hour');
      await tester.enterText(fields.last, '$minute'.padLeft(2, '0'));
      await tester.tap(find.text(period));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    /// Stops the timer that waits for the next planned slot.
    Future<void> stop(WidgetTester tester, TestApp app) async {
      await tester.pumpWidget(const SizedBox());
      app.container.dispose();
      await tester.pump();
    }

    testWidgets('are locked without Plus', (tester) async {
      await show(tester, screen: const CustomizeScreen());
      for (final text in [
        'Add times such as 3:33 or 4:44. Included with Plus.',
        'No messages while you sleep. Included with Plus.',
      ]) {
        await tester.scrollUntilVisible(find.text(text), 100);
      }
      expect(find.text('Add your own time'), findsNothing);
      expect(find.byType(SwitchListTile), findsNothing);
    });

    testWidgets('times can be added, changed and removed', (tester) async {
      final app = await showOwned(tester);
      await tap(tester, find.text('Add your own time'));
      await pick(tester, 'Add a time', 4, 44, 'AM');
      expect(find.text('4:44 AM'), findsOneWidget);
      expect((await saved(app)).customTimes, [(hour: 4, minute: 44)]);
      expect(app.gateway.pending, hasLength(60));

      await tap(tester, find.text('4:44 AM'));
      await pick(tester, 'Change this time', 3, 33, 'AM');
      expect(find.text('4:44 AM'), findsNothing);
      expect((await saved(app)).customTimes, [early]);

      await tap(tester, find.byTooltip('Remove 3:33 AM'));
      expect(find.text('3:33 AM'), findsNothing);
      expect((await saved(app)).customTimes, isEmpty);
      await stop(tester, app);
    });

    testWidgets('adding a time that is already there says so', (tester) async {
      final app = await showOwned(tester, times: [early]);
      await tap(tester, find.text('Add your own time'));
      await pick(tester, 'Add a time', 3, 33, 'AM');
      expect(find.text('You already have that time.'), findsOneWidget);
      expect((await saved(app)).customTimes, [early]);
      await stop(tester, app);
    });

    testWidgets('the number of times is limited', (tester) async {
      const limit = 'You can add up to 10 times. Remove one to add another.';
      final app = await showOwned(
        tester,
        times: [
          for (var i = 0; i < UserSettings.maxCustomTimes; i++)
            (hour: 3, minute: i),
        ],
      );
      await tap(tester, find.text('Add your own time'));
      expect(find.text(limit), findsOneWidget);
      expect(find.text('Add a time'), findsNothing);

      // A full list can still be changed.
      await tap(tester, find.text('3:00 AM'));
      await pick(tester, 'Change this time', 3, 33, 'AM');
      expect(
        (await saved(app)).customTimes,
        allOf(hasLength(UserSettings.maxCustomTimes), contains(early)),
      );

      await tap(tester, find.byTooltip('Remove 3:33 AM'));
      await tap(tester, find.text('Add your own time'));
      await pick(tester, 'Add a time', 4, 44, 'AM');
      expect(find.text(limit), findsNothing);
      expect(
        (await saved(app)).customTimes,
        allOf(
          hasLength(UserSettings.maxCustomTimes),
          contains((hour: 4, minute: 44)),
        ),
      );
      await stop(tester, app);
    });

    testWidgets('both free schedules can be off with a custom time', (
      tester,
    ) async {
      final app = await showOwned(
        tester,
        times: [early],
        screen: const SettingsScreen(),
      );
      await tester.tap(find.text('Angel times'));
      await tester.pumpAndSettle();
      expectSelected(tester, angelTimes: false, hourly: false);
      expect(await stored(app), 'none');
      await stop(tester, app);
    });

    testWidgets('the last time stays if both schedules are off', (
      tester,
    ) async {
      final app = await showOwned(tester, times: [early], schedule: .none);
      await tap(tester, find.byTooltip('Remove 3:33 AM'));
      expect(
        find.textContaining('That would leave no times for messages'),
        findsOneWidget,
      );
      expect((await saved(app)).customTimes, [early]);
      await stop(tester, app);
    });

    testWidgets('the last schedule stays on if all else is quiet', (
      tester,
    ) async {
      final app = await showOwned(
        tester,
        times: [early],
        quietHours: night,
        screen: const SettingsScreen(),
      );
      await tester.tap(find.text('Angel times'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Keep at least one schedule or time on'),
        findsOneWidget,
      );
      expectSelected(tester, angelTimes: true, hourly: false);
      expect(await stored(app), 'angelTimes');
      await stop(tester, app);
    });

    testWidgets('quiet hours can be turned on, changed and turned off', (
      tester,
    ) async {
      final app = await showOwned(tester);
      await tap(tester, find.byType(Switch));
      await pick(tester, 'Quiet hours start', 10, 0, 'PM');
      await pick(tester, 'Quiet hours end', 7, 0, 'AM');
      expect((await saved(app)).quietHours, night);
      expect(find.text('10:00 PM to 7:00 AM'), findsOneWidget);

      await tap(tester, find.text('10:00 PM to 7:00 AM'));
      await pick(tester, 'Quiet hours start', 9, 0, 'AM');
      await pick(tester, 'Quiet hours end', 5, 0, 'PM');
      expect(find.text('9:00 AM to 5:00 PM'), findsOneWidget);

      await tap(tester, find.byType(Switch));
      expect((await saved(app)).quietHours, isNull);
      expect(find.text('9:00 AM to 5:00 PM'), findsNothing);
      await stop(tester, app);
    });

    testWidgets('quiet hours that cannot be used say why', (tester) async {
      final app = await showOwned(tester);
      for (final (end, message) in [
        (11, 'Those quiet hours would leave no times'),
        (10, 'Choose a different start and end'),
      ]) {
        await tap(tester, find.byType(Switch));
        await pick(tester, 'Quiet hours start', 10, 0, 'AM');
        await pick(tester, 'Quiet hours end', end, 0, end == 11 ? 'PM' : 'AM');
        expect(find.textContaining(message), findsOneWidget);
        expect((await saved(app)).quietHours, isNull);
      }
      await stop(tester, app);
    });

    testWidgets('cancelling a picker changes nothing', (tester) async {
      final app = await showOwned(tester);
      await tap(tester, find.byType(Switch));
      await pick(tester, 'Quiet hours start', 10, 0, 'PM');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await saved(app)).quietHours, isNull);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      await stop(tester, app);
    });

    testWidgets('a time that cannot be saved says so', (tester) async {
      final app = await showOwned(tester, times: [early]);
      await app.db.customStatement(
        'CREATE TRIGGER fail BEFORE UPDATE OF custom_times ON app_settings '
        "BEGIN SELECT RAISE(ABORT, 'broken'); END",
      );
      await tap(tester, find.byTooltip('Remove 3:33 AM'));
      expect(
        find.text('Your choice could not be saved. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('3:33 AM'), findsOneWidget);
      await stop(tester, app);
    });

    testWidgets('a time in quiet hours is marked', (tester) async {
      final app = await showOwned(tester, times: [early], quietHours: night);
      expect(find.text('Not used during quiet hours'), findsOneWidget);
      await stop(tester, app);
    });

    testWidgets('Settings points out that no messages are planned', (
      tester,
    ) async {
      final app = await showOwned(tester, screen: const SettingsScreen());
      final row = find.text('Your own times and quiet hours');
      await tester.scrollUntilVisible(row, 100);
      // Can't be saved this way, but a refund can lead to it.
      await app.db.customStatement("UPDATE app_settings SET schedule = 'none'");
      app.container.invalidate(settingsProvider);
      await tester.pumpAndSettle();
      expect(row, findsNothing);
      expect(
        find.text('No messages are planned. Tap to change that.'),
        findsOneWidget,
      );
      await stop(tester, app);
    });

    testWidgets('explain when a free choice left only quiet times', (
      tester,
    ) async {
      final app = await showOwned(
        tester,
        schedule: .hourly,
        quietHours: const QuietHours(
          start: (hour: 11, minute: 0),
          end: (hour: 23, minute: 0),
        ),
      );
      final settings = app.container.read(settingsRepositoryProvider);
      await settings.setPlusOwned(false);
      await settings.setSchedule(.angelTimes);
      await settings.setPlusOwned(true);
      app.container.invalidate(settingsProvider);
      await tester.pumpAndSettle();
      expect(find.text('No messages are planned'), findsOneWidget);
      await tap(tester, find.byType(Switch));
      expect(find.text('No messages are planned'), findsNothing);
      await stop(tester, app);
    });

    testWidgets('fit a small phone with large text and read well', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final app = await showOwned(
        tester,
        times: [early],
        quietHours: night,
        textScale: 3,
      );
      for (final text in [
        '3:33 AM',
        'Add your own time',
        'Quiet hours',
        '10:00 PM to 7:00 AM',
      ]) {
        await tester.scrollUntilVisible(find.text(text), 100);
        await tester.pumpAndSettle();
        expect(tester.getRect(find.text(text)).right, lessThan(320));
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      await tap(tester, find.text('Add your own time'));
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await stop(tester, app);
    });
  });

  group('checking for new messages', () {
    const title = 'Check for new messages';
    const checking = 'Checking for new messages…';
    const upToDate = 'Your messages are up to date.';
    const failed = "Couldn't check for messages. Please try again later.";

    /// Shows Settings with one stored message and brings the row into view.
    Future<TestApp> showRow(
      WidgetTester tester,
      FakeMessageApi api, {
      double textScale = 1,
    }) async {
      final app = await show(tester, api: api, textScale: textScale);
      // Without a message, filling the queue would wait for the asset bundle.
      await app.container.read(messageRepositoryProvider).saveMessages([
        testMessage('a'),
      ]);
      await tester.scrollUntilVisible(find.text(title), 100);
      await tester.ensureVisible(find.text(title));
      await tester.pumpAndSettle();
      return app;
    }

    /// Stops the timer that waits for the next planned slot.
    Future<void> stop(WidgetTester tester, TestApp app) async {
      await tester.pumpWidget(const SizedBox());
      app.container.dispose();
      await tester.pump();
    }

    String lastDownload(DateTime at) {
      final local = at.toLocal();
      const localizations = DefaultMaterialLocalizations();
      final date = localizations.formatShortDate(local);
      final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(local));
      return 'Last downloaded $date at $time';
    }

    testWidgets('is hidden in builds without an address', (tester) async {
      await show(tester);
      await tester.scrollUntilVisible(find.text('Dark'), 100);
      expect(find.text('Messages', skipOffstage: false), findsNothing);
      expect(find.text(title, skipOffstage: false), findsNothing);
    });

    for (final (name, respond, message) in [
      (
        'two new messages',
        () => [testMessage('a'), testMessage('b'), testMessage('c')],
        "2 new messages added. They'll arrive over the coming days.",
      ),
      (
        'one new message',
        () => [testMessage('b')],
        "1 new message added. It'll arrive over the coming days.",
      ),
      ('nothing new', () => [testMessage('a', title: 'Better')], upToDate),
      (
        'no connection',
        FakeMessageApi.offline().respond,
        "You're offline. Please try again when you're connected.",
      ),
      ('an error', () => throw const FormatException('broken'), failed),
    ]) {
      testWidgets('says the result: $name', (tester) async {
        final app = await showRow(tester, FakeMessageApi(respond));
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
        await stop(tester, app);
      });
    }

    testWidgets('shows when messages were last downloaded', (tester) async {
      final api = FakeMessageApi(() => []);
      final app = await showRow(tester, api);
      expect(find.text('Not downloaded yet'), findsOneWidget);

      // An automatic download while Settings is open.
      final first = app.now;
      await app.container.read(appRefresherProvider.notifier).onAppOpened();
      await tester.pumpAndSettle();
      expect(find.text(lastDownload(first)), findsOneWidget);

      app.now = first.add(const Duration(minutes: 5));
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(api.calls, 2);
      expect(find.text(lastDownload(app.now)), findsOneWidget);

      final second = app.now;
      api.respond = () => throw const FormatException('broken');
      app.now = second.add(const Duration(minutes: 5));
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text(failed), findsOneWidget);
      expect(find.text(lastDownload(second)), findsOneWidget);
      await stop(tester, app);
    });

    testWidgets('shows progress and cannot be tapped twice', (tester) async {
      final semantics = tester.ensureSemantics();
      final response = Completer<List<Message>>();
      final api = FakeMessageApi(() => response.future);
      final app = await showRow(tester, api);
      expect(
        tester.getSemantics(find.text(title)),
        isSemantics(
          label: '$title\nNot downloaded yet',
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
          isLiveRegion: false,
        ),
      );

      await tester.tap(find.text(title));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.getSemantics(find.text(title)),
        isSemantics(
          label: '$title\n$checking',
          isEnabled: false,
          hasTapAction: false,
          isLiveRegion: true,
        ),
      );
      await tester.tap(find.text(title));
      await tester.pump();
      expect(api.calls, 1);

      response.complete([]);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.ancestor(
          of: find.text(upToDate),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.liveRegion ?? false),
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(api.calls, 2);
      await stop(tester, app);
      semantics.dispose();
    });

    testWidgets('leaving Settings does not stop it', (tester) async {
      final response = Completer<List<Message>>();
      final app = await showRow(tester, FakeMessageApi(() => response.future));
      await tester.tap(find.text(title));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());

      response.complete([testMessage('b')]);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final messages = app.container.read(messageRepositoryProvider);
      expect(await messages.find('b'), isNotNull);
      await stop(tester, app);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final response = Completer<List<Message>>();
      final app = await showRow(
        tester,
        FakeMessageApi(() => response.future),
        textScale: 3,
      );
      await tester.tap(find.text(title));
      await tester.pump();
      expect(tester.getRect(find.text(checking)).right, lessThan(320));

      // The result still appears after scrolling the row away.
      await tester.drag(find.byType(ListView), const Offset(0, 5000));
      await tester.pump();
      expect(find.text(title), findsNothing);
      response.complete([testMessage('b'), testMessage('c')]);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(tester.takeException(), isNull);

      // With text this large, it covers the middle of the list.
      ScaffoldMessenger.of(tester.element(find.byType(ListView)))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(title), 100);
      final status = find.textContaining('Last downloaded');
      expect(tester.getRect(status).right, lessThan(320));
      expect(tester.takeException(), isNull);
      await stop(tester, app);
    });
  });
}
