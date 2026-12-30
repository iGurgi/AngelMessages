import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/features/notifications/presentation/settings_screen.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

void main() {
  Future<void> show(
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

  testWidgets('the selected schedule is outlined and bold', (tester) async {
    await show(tester);
    void expectSelected(String title, {required bool selected}) {
      expect(shapeOf(tester, title).side.color.a, selected ? 1 : 0);
      expect(
        tester.widget<Text>(find.text(title)).style?.fontWeight,
        selected ? FontWeight.w700 : null,
      );
    }

    expectSelected('Angel times', selected: true);
    expectSelected('Every hour', selected: false);
    final position = tester.getTopLeft(find.text('Every hour'));

    await tester.tap(find.text('Every hour'));
    await tester.pumpAndSettle();
    expectSelected('Angel times', selected: false);
    expectSelected('Every hour', selected: true);
    expect(tester.getTopLeft(find.text('Every hour')), position);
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

  testWidgets('screen readers get each schedule as one option', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    final options = <SemanticsNode>[];
    void visit(SemanticsNode node) {
      // Merged nodes are part of their parent, not separate stops.
      if (node.isMergedIntoParent) return;
      if (node.getSemanticsData().flagsCollection.isInMutuallyExclusiveGroup) {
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
    ]);
    semantics.dispose();
  });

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
