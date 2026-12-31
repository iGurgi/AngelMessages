import 'dart:async';
import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/time/clock.dart';
import '../../home_widget/application/widget_updater.dart';
import '../../messages/application/favorites.dart';
import '../../messages/application/message_providers.dart';
import '../../messages/domain/message_sync_result.dart';
import '../data/settings_repository.dart';
import '../domain/message_times.dart';
import '../domain/notification_schedule.dart';
import '../domain/theme_choice.dart';
import 'notification_providers.dart';

part 'app_refresher.g.dart';

/// Keeps messages, notifications, widgets and the screens up to date while the
/// app is open.
@Riverpod(keepAlive: true)
class AppRefresher extends _$AppRefresher {
  static const _retryDelay = Duration(minutes: 1);

  Timer? _nextSlotTimer;

  @override
  void build() => ref.onDispose(() => _nextSlotTimer?.cancel());

  /// Called when the app is opened or returns to the foreground.
  Future<void> onAppOpened() async {
    await refresh();
    if (!ref.mounted) return;
    // The queue is already filled from stored messages, so a slow or missing
    // connection does not hold anything up.
    final result = await ref.read(messageSyncServiceProvider).syncIfDue();
    if (result is MessagesUpdated && ref.mounted) await refresh();
  }

  /// Downloads messages now, even if the last download was recent.
  Future<MessageSyncResult> checkForMessages() async {
    final result = await ref.read(messageSyncServiceProvider).sync();
    if (result is MessagesUpdated && ref.mounted) await refresh();
    return result;
  }

  /// Marks past slots as shown, refills the queue and updates the screens and
  /// widgets.
  Future<void> refresh() async {
    final planner = ref.read(notificationPlannerProvider);
    try {
      await planner.refill();
    } on Exception catch (error, stackTrace) {
      // Reading messages has to keep working if notifications do not.
      developer.log(
        'Could not refill the notification queue',
        name: 'notifications',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
    if (!ref.mounted) return;
    // The screens don't have to wait for the widgets.
    unawaited(ref.read(widgetUpdaterProvider).update());
    ref
      ..invalidate(currentMessageProvider)
      // The background task may have corrected their text.
      ..invalidate(favoritesProvider)
      ..invalidate(favoriteMessageProvider)
      ..invalidate(notificationStatusProvider)
      ..invalidate(settingsProvider);

    final DateTime? next;
    try {
      next = await planner.nextSlot();
    } on Exception catch (error, stackTrace) {
      developer.log(
        'Could not read the next planned time',
        name: 'notifications',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      // Without a timer, Today would not change until the app is next opened.
      if (ref.mounted) _refreshAfter(_retryDelay);
      return;
    }
    if (next == null || !ref.mounted) return;
    final wait = next.difference(ref.read(clockProvider)());
    _refreshAfter(
      (wait.isNegative ? Duration.zero : wait) + const Duration(seconds: 1),
    );
  }

  void _refreshAfter(Duration delay) {
    _nextSlotTimer?.cancel();
    _nextSlotTimer = Timer(delay, () => unawaited(refresh()));
  }

  /// Like the other changes to message times, throws a
  /// [NoMessageTimesException] if none would be left.
  Future<void> setSchedule(NotificationSchedule schedule) =>
      _changeTimes((settings) => settings.setSchedule(schedule));

  Future<void> changeCustomTimes({TimeOfDaySlot? remove, TimeOfDaySlot? add}) =>
      _changeTimes(
        (settings) => settings.changeCustomTimes(remove: remove, add: add),
      );

  Future<void> setQuietHours(QuietHours? quietHours) =>
      _changeTimes((settings) => settings.setQuietHours(quietHours));

  Future<void> _changeTimes(
    Future<void> Function(SettingsRepository settings) save,
  ) async {
    await save(ref.read(settingsRepositoryProvider));
    if (!ref.mounted) return;
    // Shows the choice right away, because refilling the queue takes a moment.
    ref.invalidate(settingsProvider);
    await refresh();
  }

  /// Leaves the notification queue alone, because it does not depend on the
  /// theme.
  Future<void> setTheme(ThemeChoice theme) async {
    await ref.read(settingsRepositoryProvider).setTheme(theme);
    if (ref.mounted) ref.invalidate(settingsProvider);
  }

  /// Shows the system permission prompt and returns whether it was granted.
  Future<bool> requestPermission() async {
    final granted = await ref
        .read(notificationGatewayProvider)
        .requestPermission();
    if (!ref.mounted) return granted;
    await ref.read(settingsRepositoryProvider).recordPermissionRequest();
    if (ref.mounted) await refresh();
    return granted;
  }

  Future<void> dismissPrompt() async {
    await ref.read(settingsRepositoryProvider).dismissPrompt();
    if (ref.mounted) ref.invalidate(settingsProvider);
  }
}
