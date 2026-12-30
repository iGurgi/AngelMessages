import 'dart:async';

import 'package:angel_messages/app/app.dart';
import 'package:angel_messages/app/router.dart';
import 'package:angel_messages/app/startup_theme.dart';
import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/core/database/app_database.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/notifications/data/settings_repository.dart';
import 'package:angel_messages/features/notifications/domain/theme_choice.dart';
import 'package:angel_messages/features/notifications/domain/user_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

class _StuckSettings extends SettingsRepository {
  _StuckSettings(super.db);

  @override
  Future<UserSettings> load() => Completer<UserSettings>().future;
}

void main() {
  void setDevice(WidgetTester tester, Brightness brightness) {
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  /// Builds only the first frame.
  Future<TestApp> start(
    WidgetTester tester, {
    ThemeChoice startupTheme = .system,
    ThemeChoice? saved,
  }) async {
    final app = TestApp();
    addTearDown(app.close);
    if (saved != null) {
      await app.container.read(settingsRepositoryProvider).setTheme(saved);
    }
    final messages = app.container.read(messageRepositoryProvider);
    await messages.saveMessages([testMessage('a')]);
    await messages.open('a');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: AngelMessagesApp(startupTheme: startupTheme),
      ),
    );
    return app;
  }

  /// Stops the timer that waits for the next planned slot.
  Future<void> stop(WidgetTester tester, TestApp app) async {
    await tester.pumpWidget(const SizedBox());
    app.container.dispose();
    await tester.pump();
  }

  Brightness shown(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).last)).brightness;

  Future<void> pick(WidgetTester tester, String title) async {
    await tester.scrollUntilVisible(
      find.text(title),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  testWidgets('each choice applies at once on every screen', (tester) async {
    setDevice(tester, .light);
    final app = await start(tester);
    await tester.pumpAndSettle();
    final queue = Map.of(app.gateway.pending);
    final slots = await app.db.select(app.db.plannedSlots).get();
    for (final (title, choice, brightness) in [
      ('Dark', ThemeChoice.dark, Brightness.dark),
      ('Light', ThemeChoice.light, Brightness.light),
      ('Dark', ThemeChoice.dark, Brightness.dark),
      ('Same as device', ThemeChoice.system, Brightness.light),
    ]) {
      app.container.read(routerProvider).go(settingsLocation);
      await tester.pumpAndSettle();
      await pick(tester, title);
      expect(shown(tester), brightness);
      final saved = await app.container.read(settingsRepositoryProvider).load();
      expect(saved.theme, choice);
      for (final location in [todayLocation, locationForMessage('a')]) {
        app.container.read(routerProvider).go(location);
        await tester.pumpAndSettle();
        expect(shown(tester), brightness);
      }
    }
    expect(app.gateway.pending, queue);
    expect(await app.db.select(app.db.plannedSlots).get(), slots);
    await stop(tester, app);
  });

  testWidgets('a theme that cannot be saved says so', (tester) async {
    const message = 'Your choice could not be saved. Please try again.';
    setDevice(tester, .light);
    final app = await start(tester);
    app.container.read(routerProvider).go(settingsLocation);
    await tester.pumpAndSettle();
    await app.db.customStatement(
      'CREATE TRIGGER fail BEFORE UPDATE OF theme ON app_settings '
      "BEGIN SELECT RAISE(ABORT, 'broken'); END",
    );
    await pick(tester, 'Dark');
    expect(find.text(message), findsOneWidget);
    expect(shown(tester), Brightness.light);

    // Trying again works.
    await app.db.customStatement('DROP TRIGGER fail');
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await pick(tester, 'Dark');
    expect(find.text(message), findsNothing);
    expect(shown(tester), Brightness.dark);
    await stop(tester, app);
  });

  testWidgets('only "Same as device" follows the device', (tester) async {
    for (final (choice, onDark, onLight) in [
      (ThemeChoice.system, Brightness.dark, Brightness.light),
      (ThemeChoice.light, Brightness.light, Brightness.light),
      (ThemeChoice.dark, Brightness.dark, Brightness.dark),
    ]) {
      setDevice(tester, .light);
      final app = await start(tester, startupTheme: choice, saved: choice);
      await tester.pumpAndSettle();
      expect(shown(tester), onLight);
      setDevice(tester, .dark);
      await tester.pumpAndSettle();
      expect(shown(tester), onDark);
      setDevice(tester, .light);
      await tester.pumpAndSettle();
      expect(shown(tester), onLight);
      await stop(tester, app);
    }
  });

  testWidgets('the first frame uses the saved theme', (tester) async {
    setDevice(tester, .light);
    final settings = TestApp();
    addTearDown(settings.close);
    final repository = settings.container.read(settingsRepositoryProvider);
    await repository.setTheme(.dark);
    final theme = await loadStartupTheme(repository);
    final app = await start(tester, startupTheme: theme, saved: theme);
    expect(shown(tester), Brightness.dark);
    await stop(tester, app);
  });

  testWidgets('system bar icons stay readable when the themes differ', (
    tester,
  ) async {
    for (final (choice, device, icons) in [
      (ThemeChoice.dark, Brightness.light, Brightness.light),
      (ThemeChoice.light, Brightness.dark, Brightness.dark),
    ]) {
      setDevice(tester, device);
      final app = await start(tester, startupTheme: choice, saved: choice);
      for (final location in [
        todayLocation,
        locationForMessage('a'),
        settingsLocation,
      ]) {
        app.container.read(routerProvider).go(location);
        await tester.pumpAndSettle();
        final style = SystemChrome.latestStyle!;
        // iOS gets the brightness behind the icons, Android that of the icons.
        expect(style.statusBarBrightness, isNot(icons));
        expect(style.statusBarIconBrightness, icons);
        if (defaultTargetPlatform == .android) {
          expect(style.systemNavigationBarIconBrightness, icons);
          expect(
            ThemeData.estimateBrightnessForColor(
              style.systemNavigationBarColor!,
            ),
            isNot(icons),
          );
          expect(style.systemNavigationBarContrastEnforced, isFalse);
          // The bar continues what the screen shows above it.
          final theme = buildTheme(shown(tester));
          expect(
            style.systemNavigationBarColor,
            location == settingsLocation
                ? theme.colorScheme.surface
                : theme.extension<SkyColors>()!.bottom,
          );
        }
      }
      await stop(tester, app);
    }
  }, variant: const TargetPlatformVariant({.android, .iOS}));

  group('loading the theme at startup', () {
    test('follows the device by default', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      expect(
        await loadStartupTheme(SettingsRepository(db)),
        ThemeChoice.system,
      );
    });

    test('follows the device if the database cannot be opened', () async {
      final db = AppDatabase(
        NativeDatabase.memory(setup: (_) => throw Exception('broken')),
      );
      addTearDown(db.close);
      expect(
        await loadStartupTheme(SettingsRepository(db)),
        ThemeChoice.system,
      );
    });

    test('follows the device if the stored name is unknown', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      await db.customStatement("UPDATE app_settings SET theme = 'sepia'");
      expect(
        await loadStartupTheme(SettingsRepository(db)),
        ThemeChoice.system,
      );
    });

    test('does not wait forever', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final theme = await loadStartupTheme(
        _StuckSettings(db),
        timeout: const Duration(milliseconds: 10),
      );
      expect(theme, ThemeChoice.system);
    });
  });
}
