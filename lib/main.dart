import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/font_license.dart';
import 'app/router.dart';
import 'app/startup_theme.dart';
import 'features/background/application/background_refresh.dart';
import 'features/home_widget/application/widget_updater.dart';
import 'features/home_widget/domain/widget_message.dart';
import 'features/notifications/application/notification_providers.dart';
import 'features/plus/application/plus_purchases.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicense();
  final container = ProviderContainer();

  // No step may keep the app from opening.
  // Starts listening for purchases, without waiting for the store.
  await _guard('plus', () async => container.read(plusPurchasesProvider));
  await _guard('notifications', () => _connectNotifications(container));
  await _guard('home_widget', () => _connectWidgets(container));
  final theme = await loadStartupTheme(
    container.read(settingsRepositoryProvider),
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: AngelMessagesApp(startupTheme: theme),
    ),
  );
  await _guard('background_refresh', registerBackgroundRefresh);
}

/// Opens the right message for taps, including the tap that launched the app.
Future<void> _connectNotifications(ProviderContainer container) async {
  final gateway = container.read(notificationGatewayProvider);
  await gateway.initialize(
    onTap: (id) => container.read(routerProvider).go(locationForMessage(id)),
  );
  if (await gateway.launchNotification() case (:final messageId)) {
    container.read(routerProvider).go(locationForMessage(messageId));
  }
}

/// Opens what a tapped widget shows, including the tap that launched the app.
Future<void> _connectWidgets(ProviderContainer container) async {
  void open(WidgetTap tap) => container
      .read(routerProvider)
      .go(
        tap.messageId == null
            ? plusLocation
            : locationForMessage(tap.messageId),
      );
  final gateway = container.read(widgetGatewayProvider);
  gateway.taps.listen(open);
  if (await gateway.launchTap() case final tap?) open(tap);
}

Future<void> _guard(String name, Future<void> Function() action) async {
  try {
    await action();
  } on Exception catch (error, stackTrace) {
    developer.log(
      'Setup failed',
      name: name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
