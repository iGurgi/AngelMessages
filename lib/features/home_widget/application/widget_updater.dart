import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/time/clock.dart';
import '../../messages/application/message_providers.dart';
import '../../messages/data/message_repository.dart';
import '../../notifications/application/notification_planner.dart';
import '../../notifications/application/notification_providers.dart';
import '../../notifications/data/settings_repository.dart';
import '../data/widget_gateway.dart';
import '../domain/widget_message.dart';

part 'widget_updater.g.dart';

@Riverpod(keepAlive: true)
WidgetGateway widgetGateway(Ref ref) => const HomeWidgetGateway();

@Riverpod(keepAlive: true)
WidgetUpdater widgetUpdater(Ref ref) => WidgetUpdater(
  gateway: ref.watch(widgetGatewayProvider),
  messages: ref.watch(messageRepositoryProvider),
  planner: ref.watch(notificationPlannerProvider),
  settings: ref.watch(settingsRepositoryProvider),
  clock: ref.watch(clockProvider),
);

/// Keeps the home and lock screen widgets in step with the Today screen.
class WidgetUpdater {
  WidgetUpdater({
    required this._gateway,
    required this._messages,
    required this._planner,
    required this._settings,
    required this._clock,
  });

  static const invitationTitle = 'Angel Messages Plus';
  static const invitationBody =
      'Unlock Plus to see your current message here. Tap to learn more.';

  final WidgetGateway _gateway;
  final MessageRepository _messages;
  final NotificationPlanner _planner;
  final SettingsRepository _settings;
  final Clock _clock;

  Future<void> _previous = Future.value();

  /// Sends the current and planned messages to the widgets, or an invitation
  /// without Plus. Calls run one after another, so the newest data is sent last.
  ///
  /// Never throws, because everything else has to work without widgets.
  Future<void> update() => _previous = _previous.then((_) => _update());

  Future<void> _update() async {
    try {
      final messages = (await _settings.load()).plusOwned
          ? await _currentAndPlanned()
          : [
              WidgetMessage(
                from: _clock(),
                title: invitationTitle,
                body: invitationBody,
                tap: (messageId: null),
              ),
            ];
      // Whatever a widget already shows is better than nothing.
      if (messages.isNotEmpty) await _gateway.show(messages);
    } on Object catch (error, stackTrace) {
      developer.log(
        'Could not update the widgets',
        name: 'home_widget',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<List<WidgetMessage>> _currentAndPlanned() async {
    final current = await _messages.currentMessage();
    return [
      if (current != null)
        WidgetMessage(
          from: _clock(),
          title: current.title,
          body: current.body,
          tap: (messageId: current.id),
        ),
      for (final planned in await _planner.plannedNotifications())
        // The last one has no message. Widgets keep the one before it.
        if (planned.messageId case final id?)
          WidgetMessage(
            from: planned.at,
            title: planned.title,
            body: planned.body,
            tap: (messageId: id),
          ),
    ];
  }
}
