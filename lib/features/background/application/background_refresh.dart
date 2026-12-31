import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import '../../home_widget/application/widget_updater.dart';
import '../../messages/application/message_providers.dart';
import '../../notifications/application/notification_providers.dart';

/// Also listed in `ios/Runner/Info.plist` and `ios/Runner/AppDelegate.swift`.
const backgroundRefreshTask = 'com.iGurgi.angelMessages.refresh';

const _interval = Duration(hours: 24);

/// Asks the system to run [runBackgroundRefresh] about once a day.
Future<void> registerBackgroundRefresh() async {
  await Workmanager().initialize(backgroundRefreshDispatcher);
  await Workmanager().registerPeriodicTask(
    backgroundRefreshTask,
    backgroundRefreshTask,
    frequency: _interval,
    initialDelay: _interval,
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}

@pragma('vm:entry-point')
void backgroundRefreshDispatcher() {
  Workmanager().executeTask((_, _) async {
    final container = ProviderContainer();
    try {
      await container.read(notificationGatewayProvider).initialize();
      await runBackgroundRefresh(container);
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Background refresh failed',
        name: 'background_refresh',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      container.dispose();
    }
  });
}

/// Syncs, then refills the queue whether or not the sync worked, and updates
/// the widgets even if notifications failed.
Future<void> runBackgroundRefresh(ProviderContainer container) async {
  await container.read(messageSyncServiceProvider).sync();
  try {
    await container.read(notificationPlannerProvider).refill();
  } finally {
    await container.read(widgetUpdaterProvider).update();
  }
}
