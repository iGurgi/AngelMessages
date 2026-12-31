import 'package:drift/drift.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/device_location.dart';
import '../../messages/data/message_repository.dart';
import '../../messages/domain/message_picker.dart';
import '../data/notification_gateway.dart';
import '../data/settings_repository.dart';
import '../domain/message_times.dart';
import '../domain/scheduled_notification.dart';

/// Assigns messages to upcoming notification times and keeps the operating
/// system's queue in step with that plan.
class NotificationPlanner {
  NotificationPlanner({
    required this._db,
    required this._messages,
    required this._settings,
    required this._gateway,
    required this._picker,
    required this._clock,
    required this._resolveLocation,
  });

  /// iOS keeps only 64 pending notifications.
  static const maxPending = 60;

  static const invitationTitle = 'Your angels are waiting';
  static const invitationBody =
      'Open Angel Messages to keep your messages coming.';

  final AppDatabase _db;
  final MessageRepository _messages;
  final SettingsRepository _settings;
  final NotificationGateway _gateway;
  final MessagePicker _picker;
  final Clock _clock;
  final LocationResolver _resolveLocation;

  Future<void> _previous = Future.value();

  /// Marks past slots as shown and fills the queue. Safe to call repeatedly:
  /// calls run one after another, and unchanged slots keep their message.
  Future<void> refill() {
    final run = _previous.then((_) => _refill());
    // A failure is reported to its own caller and must not block later calls.
    _previous = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// The next planned time, or null if nothing is planned.
  Future<DateTime?> nextSlot() async {
    final slot =
        await (_db.select(_db.plannedSlots)
              ..orderBy([(s) => OrderingTerm.asc(s.notifyAt)])
              ..limit(1))
            .getSingleOrNull();
    return slot?.notifyAt;
  }

  Future<void> _refill() async {
    final location = await _resolveLocation();
    // Also makes sure there is a message for the Today screen, so that the
    // first notification does not repeat it.
    final current = await _messages.currentMessage();
    await _db.writeTransaction(() => _plan(location, current?.id));
    await _deliverPlan();
  }

  Future<void> _plan(tz.Location location, String? currentId) async {
    final times = upcomingTimes(
      (await _settings.load()).messageTimes,
      now: _clock(),
      location: location,
      count: maxPending,
    );
    final existing = await (_db.select(
      _db.plannedSlots,
    )..orderBy([(s) => OrderingTerm.asc(s.notifyAt)])).get();
    final states = {for (final s in await _messages.shownStates()) s.id: s};

    // Keep the plan up to the first slot that no longer fits. A notification
    // may be appearing right now, so its message must not change.
    var kept = 0;
    var previousId = currentId;
    while (kept < existing.length && kept < times.length - 1) {
      final slot = existing[kept];
      final id = slot.messageId;
      if (id == null || !slot.notifyAt.isAtSameMomentAs(times[kept])) break;
      states[id] = states[id]!.shownOnceMore;
      previousId = id;
      kept++;
    }
    for (final slot in existing.skip(kept)) {
      await _db.delete(_db.plannedSlots).delete(slot);
    }

    for (final (index, time) in times.indexed.skip(kept)) {
      final isLast = index == times.length - 1;
      final id = isLast
          ? null
          : _picker.pick(states.values, previousId: previousId);
      if (id != null) {
        states[id] = states[id]!.shownOnceMore;
        previousId = id;
      }
      await _db
          .into(_db.plannedSlots)
          .insert(
            PlannedSlotsCompanion.insert(notifyAt: time, messageId: Value(id)),
          );
    }
  }

  Future<void> _deliverPlan() async {
    final status = await _gateway.status();
    final planned = status.enabled
        ? await plannedNotifications()
        : const <ScheduledNotification>[];

    // Cancel first, so that the queue never exceeds the iOS limit.
    final plannedIds = {for (final n in planned) n.id};
    for (final id in await _gateway.pendingIds()) {
      if (!plannedIds.contains(id)) await _gateway.cancel(id);
    }
    for (final notification in planned) {
      // Scheduling can take a moment, and the system rejects past times.
      if (!notification.at.isAfter(_clock())) continue;
      await _gateway.schedule(notification, exact: status.exact);
    }
  }

  /// Everything planned, in order, whether or not notifications are on.
  Future<List<ScheduledNotification>> plannedNotifications() async {
    final query = _db.select(_db.plannedSlots).join([
      leftOuterJoin(
        _db.messages,
        _db.messages.id.equalsExp(_db.plannedSlots.messageId),
      ),
    ])..orderBy([OrderingTerm.asc(_db.plannedSlots.notifyAt)]);
    return [
      for (final row in await query.get())
        _toNotification(
          row.readTable(_db.plannedSlots),
          row.readTableOrNull(_db.messages),
        ),
    ];
  }

  static ScheduledNotification _toNotification(
    PlannedSlotRow slot,
    MessageRow? message,
  ) => ScheduledNotification(
    at: slot.notifyAt.toUtc(),
    title: message?.title ?? invitationTitle,
    body: message?.body ?? invitationBody,
    messageId: message?.id,
  );
}
