import 'package:angel_messages/app/app.dart';
import 'package:angel_messages/app/router.dart';
import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/domain/message.dart';
import 'package:angel_messages/features/messages/domain/message_theme.dart';
import 'package:angel_messages/features/messages/presentation/message_theme_style.dart';
import 'package:angel_messages/features/messages/presentation/message_view.dart';
import 'package:angel_messages/features/notifications/application/app_refresher.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

void main() {
  Future<void> show(WidgetTester tester, AsyncValue<Message?> message) =>
      tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: MessageView(message: message, onRetry: () {}),
          ),
        ),
      );

  double opacityOf(WidgetTester tester, String text) => tester
      .widget<Opacity>(
        find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
      )
      .opacity;

  testWidgets('a new message fades and lifts in once', (tester) async {
    await show(tester, const AsyncLoading());
    await show(tester, AsyncData(testMessage('a')));
    expect(opacityOf(tester, 'Title a'), 0);
    final start = tester.getTopLeft(find.text('Title a')).dy;

    await tester.pump(const Duration(milliseconds: 200));
    expect(opacityOf(tester, 'Title a'), inExclusiveRange(0, 1));

    await tester.pumpAndSettle();
    expect(opacityOf(tester, 'Title a'), 1);
    expect(tester.getTopLeft(find.text('Title a')).dy, lessThan(start));
  });

  testWidgets('only a different message plays the animation again', (
    tester,
  ) async {
    await show(tester, AsyncData(testMessage('a')));
    await tester.pumpAndSettle();

    // The same message, with its text corrected by a sync.
    await show(tester, AsyncData(testMessage('a', title: 'Corrected')));
    expect(opacityOf(tester, 'Corrected'), 1);
    expect(tester.hasRunningAnimations, isFalse);

    await show(tester, AsyncData(testMessage('b')));
    expect(opacityOf(tester, 'Title b'), 0);
    await tester.pumpAndSettle();
    expect(opacityOf(tester, 'Title b'), 1);
  });

  testWidgets('refreshing or returning to the app does not replay it', (
    tester,
  ) async {
    final app = TestApp();
    addTearDown(app.close);
    final messages = app.container.read(messageRepositoryProvider);
    await messages.saveMessages([testMessage('a')]);
    await messages.open('a');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: const AngelMessagesApp(),
      ),
    );
    await tester.pumpAndSettle();

    var loads = 0;
    app.container.listen(currentMessageProvider, (_, next) {
      if (next is AsyncData && !next.isLoading) loads++;
    });
    Future<void> expectStill() async {
      final before = loads;
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(opacityOf(tester, 'Title a'), 1);
      }
      expect(loads, greaterThan(before), reason: 'The message was reloaded');
    }

    await app.container.read(appRefresherProvider.notifier).refresh();
    await expectStill();

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await expectStill();

    app.container.read(routerProvider).go(settingsLocation);
    await tester.pumpAndSettle();
    app.container.read(routerProvider).go(todayLocation);
    await tester.pump();
    expect(opacityOf(tester, 'Title a'), 1);
    await tester.pumpAndSettle();

    // Stops the timer that waits for the next planned slot.
    await tester.pumpWidget(const SizedBox());
    app.container.dispose();
    await tester.pump();
  });

  for (final (platform, features) in [
    ('Android', const FakeAccessibilityFeatures(disableAnimations: true)),
    ('iOS', const FakeAccessibilityFeatures(reduceMotion: true)),
  ]) {
    testWidgets('reduced motion on $platform skips the animation', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = features;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await show(tester, AsyncData(testMessage('a')));
      expect(opacityOf(tester, 'Title a'), 1);
      final position = tester.getTopLeft(find.text('Title a'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Title a')), position);
    });
  }

  testWidgets('screen readers get only the title and text', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, AsyncData(testMessage('a')));
    // Readable from the first frame, while still fading in.
    expect(find.semantics.byLabel('Title a'), findsOne);
    final labels = <String>[];
    void visit(SemanticsNode node) {
      if (node.label.isNotEmpty) labels.add(node.label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(MessageView)));
    expect(labels, ['Title a', 'Body a']);
    expect(
      tester.getSemantics(find.text('Title a')),
      isSemantics(label: 'Title a', isHeader: true),
    );
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  BorderSide borderOf(WidgetTester tester) =>
      (tester.widget<Card>(find.byType(Card)).shape! as RoundedRectangleBorder)
          .side;

  testWidgets('each theme has its own picture, name and border', (
    tester,
  ) async {
    final looks = <(IconData, String, Color)>[];
    for (final theme in MessageTheme.values) {
      await show(tester, AsyncData(testMessage(theme.name, theme: theme)));
      await tester.pumpAndSettle();
      expect(find.byIcon(theme.icon), findsOneWidget);
      expect(find.text(theme.label), findsOneWidget);
      looks.add((theme.icon, theme.label, borderOf(tester).color));
    }
    final count = MessageTheme.values.length;
    expect(looks.map((l) => l.$1).toSet(), hasLength(count));
    expect(looks.map((l) => l.$2).toSet(), hasLength(count));
    expect(looks.map((l) => l.$3).toSet(), hasLength(count));
  });

  testWidgets('a message without a theme keeps the plain card', (tester) async {
    await show(tester, AsyncData(testMessage('a')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    expect(
      borderOf(tester).color,
      buildTheme(Brightness.light).colorScheme.outlineVariant,
    );
  });

  testWidgets('every theme fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final theme in MessageTheme.values) {
      await show(tester, AsyncData(testMessage(theme.name, theme: theme)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: theme.name);
    }
  });

  testWidgets('loading, error and empty states share the card', (tester) async {
    for (final (state, content) in [
      (const AsyncLoading<Message?>(), find.byType(CircularProgressIndicator)),
      (
        AsyncError<Message?>('failed', StackTrace.empty),
        find.text('Your message could not be loaded.'),
      ),
      (
        const AsyncData<Message?>(null),
        find.text('There are no messages yet.'),
      ),
    ]) {
      await show(tester, state);
      expect(
        find.descendant(of: find.byType(Card), matching: content),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    }
  });

  testWidgets('the card leaves large text as much width as the screen allows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await show(tester, AsyncData(testMessage('a', title: 'moon')));
    await tester.pumpAndSettle();
    final title = tester.renderObject<RenderBox>(find.text('moon'));
    expect(title.constraints.maxWidth, greaterThanOrEqualTo(272));
  });
}
