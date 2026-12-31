import 'dart:async';

import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/plus/domain/store_purchase.dart';
import 'package:angel_messages/features/plus/presentation/plus_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

void main() {
  const buy = 'Buy for €4.99';
  const restore = 'Restore Purchase';
  const unlocked = 'Plus is unlocked. Thank you for your support!';

  Future<TestApp> show(
    WidgetTester tester, {
    void Function(FakeStoreGateway store)? prepare,
    bool owned = false,
    Brightness brightness = .light,
    double textScale = 1,
  }) async {
    final app = TestApp();
    addTearDown(app.close);
    prepare?.call(app.store);
    if (owned) {
      await app.container.read(settingsRepositoryProvider).setPlusOwned(true);
    }
    if (textScale == 1) {
      // Tall enough to show the buttons below the features without scrolling.
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: MaterialApp(
          theme: buildTheme(brightness),
          home: const PlusScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    return app;
  }

  testWidgets('buying unlocks Plus', (tester) async {
    final app = await show(tester);
    expect(find.text('Your own times and quiet hours'), findsOneWidget);
    expect(find.text('Home and lock screen widgets'), findsOneWidget);
    await tester.tap(find.text(buy));
    await tester.pumpAndSettle();
    expect(find.text(unlocked), findsNothing);

    app.store.report(const StorePurchase(.owned));
    await tester.pumpAndSettle();
    expect(find.text(unlocked), findsOneWidget);
    expect(find.text(buy), findsNothing);
    expect(find.text(restore), findsNothing);
  });

  testWidgets('the buttons wait while the store is busy', (tester) async {
    final sheet = Completer<void>();
    await show(tester, prepare: (store) => store.onBuy = () => sheet.future);
    await tester.tap(find.text(buy));
    await tester.pump();
    for (final (type, label) in [(FilledButton, buy), (TextButton, restore)]) {
      final button = find.ancestor(
        of: find.text(label),
        matching: find.byType(type),
      );
      expect(tester.widget<ButtonStyleButton>(button).enabled, isFalse);
    }
    expect(find.bySemanticsLabel(RegExp('Please wait')), findsOneWidget);
    sheet.complete();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Please wait')), findsNothing);
  });

  testWidgets('explains each result that unlocks nothing', (tester) async {
    final app = await show(tester);
    for (final (state, text) in [
      (StorePurchaseState.pending, 'waiting for approval'),
      (StorePurchaseState.failed, "couldn't be completed"),
    ]) {
      app.store.report(StorePurchase(state));
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget);
      expect(find.text(buy), findsOneWidget);
    }
    // Trying again removes the old result.
    await tester.tap(find.text(buy));
    await tester.pumpAndSettle();
    app.store.report(const StorePurchase(.cancelled));
    await tester.pumpAndSettle();
    expect(find.textContaining("couldn't be completed"), findsNothing);
  });

  testWidgets('restoring finds a purchase or says there is none', (
    tester,
  ) async {
    final app = await show(tester);
    await tester.tap(find.text(restore));
    await tester.pumpAndSettle();
    expect(find.textContaining('No purchase was found'), findsOneWidget);

    app.store.known = [const StorePurchase(.owned)];
    await tester.tap(find.text(restore));
    await tester.pumpAndSettle();
    expect(find.text(unlocked), findsOneWidget);
  });

  testWidgets('an old result is gone when the screen opens again', (
    tester,
  ) async {
    final app = await show(tester);
    await tester.tap(find.text(restore));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const PlusScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(restore), findsOneWidget);
    expect(find.textContaining('No purchase was found'), findsNothing);
  });

  testWidgets('explains a missing store and tries again', (tester) async {
    final app = await show(tester, prepare: (store) => store.offline = true);
    expect(find.textContaining("The store can't be reached"), findsOneWidget);
    expect(find.text(buy), findsNothing);

    app.store.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text(buy), findsOneWidget);
    expect(find.textContaining("The store can't be reached"), findsNothing);
  });

  testWidgets('explains unreadable settings and tries again', (tester) async {
    final app = TestApp();
    addTearDown(app.close);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await app.db.customStatement(
      'ALTER TABLE app_settings RENAME COLUMN plus_owned TO broken',
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const PlusScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining("Your settings couldn't be loaded"),
      findsOneWidget,
    );
    expect(find.text(buy), findsNothing);

    await app.db.customStatement(
      'ALTER TABLE app_settings RENAME COLUMN broken TO plus_owned',
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text(buy), findsOneWidget);
    expect(find.textContaining("couldn't be loaded"), findsNothing);
  });

  testWidgets('Plus stays unlocked offline', (tester) async {
    await show(tester, owned: true, prepare: (store) => store.offline = true);
    expect(find.text(unlocked), findsOneWidget);
    expect(find.textContaining("The store can't be reached"), findsNothing);
  });

  testWidgets('fits a small phone with large text and reads well', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    for (final brightness in Brightness.values) {
      final app = await show(tester, brightness: brightness, textScale: 3);
      app.store.report(const StorePurchase(.pending));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(restore), 200);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.pumpWidget(const SizedBox());
    }
    semantics.dispose();
  });
}
