import 'dart:convert';
import 'dart:developer' as developer;

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/favorite.dart';
import '../domain/message.dart';
import '../domain/message_picker.dart';

/// Stores messages and keeps track of which ones have been shown.
class MessageRepository {
  MessageRepository({
    required this._db,
    required this._clock,
    required this._picker,
    AssetBundle? assets,
  }) : _assets = assets ?? rootBundle;

  static const seedAsset = 'assets/messages/seed.json';

  final AppDatabase _db;
  final Clock _clock;
  final MessagePicker _picker;
  final AssetBundle _assets;

  /// Adds the bundled messages if there are none yet, so that the first launch
  /// works without internet.
  Future<void> seedIfEmpty() async {
    if (await _db.messages.count().getSingle() > 0) return;
    await saveMessages(await _loadSeed());
  }

  Future<List<Message>> _loadSeed() async =>
      parseMessages(jsonDecode(await _assets.loadString(seedAsset)));

  /// Gives bundled messages their theme if they were stored by a version of the
  /// app without themes. A message can be shown without one, so a failure here
  /// doesn't keep it from being read.
  Future<void> _addMissingThemes() async {
    try {
      final missing =
          await (_db.select(_db.messages)
                ..where((m) => m.id.like('starter-%') & m.theme.isNull())
                ..limit(1))
              .get();
      if (missing.isEmpty) return;
      final seed = await _loadSeed();
      await _db.writeTransaction(() async {
        for (final message in seed) {
          await (_db.update(_db.messages)
                ..where((m) => m.id.equals(message.id) & m.theme.isNull()))
              .write(MessagesCompanion(theme: Value(message.theme)));
        }
      });
    } on Object catch (error, stackTrace) {
      // Also catches errors: a missing asset throws a FlutterError.
      developer.log(
        'Could not add missing themes',
        name: 'messages',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Adds new messages and updates existing ones, leaving shown counts alone.
  /// Returns how many were new.
  Future<int> saveMessages(List<Message> messages) {
    return _db.writeTransaction(() async {
      final countBefore = await _db.messages.count().getSingle();
      final lowest = _db.messages.shownCount.min();
      final row = await (_db.selectOnly(
        _db.messages,
      )..addColumns([lowest])).getSingle();
      final startingCount = row.read(lowest) ?? 0;

      for (final message in messages) {
        final content = MessagesCompanion(
          title: Value(message.title),
          body: Value(message.body),
          updatedAt: Value(message.updatedAt),
          // A correction without a theme keeps the stored one.
          theme: Value.absentIfNull(message.theme),
        );
        await _db
            .into(_db.messages)
            .insert(
              content.copyWith(
                id: Value(message.id),
                shownCount: Value(startingCount),
              ),
              onConflict: DoUpdate((_) => content),
            );
      }
      return await _db.messages.count().getSingle() - countBefore;
    });
  }

  /// Marks every message whose notification time has passed as shown.
  Future<void> recordPastSlots() {
    return _db.writeTransaction(() async {
      final now = _clock();
      await _lowerFutureShownTimes(now);
      final isPast = _db.plannedSlots.notifyAt.isSmallerOrEqualValue(now);
      final past =
          await (_db.select(_db.plannedSlots)
                ..where((_) => isPast)
                ..orderBy([(s) => OrderingTerm.asc(s.notifyAt)]))
              .get();
      for (final slot in past) {
        if (slot.messageId case final id?) await _markShown(id, slot.notifyAt);
      }
      await (_db.delete(_db.plannedSlots)..where((_) => isPast)).go();
    });
  }

  /// Messages shown while the device clock was ahead have future times once it
  /// is corrected, and would stay the most recent until those times pass.
  ///
  /// Times are stored in whole seconds. Placing these messages one second apart
  /// just before [now] keeps their order, and a message shown right now still
  /// comes after them.
  Future<void> _lowerFutureShownTimes(DateTime now) async {
    final rows =
        await (_db.select(_db.messages)
              ..where((m) => m.lastShownAt.isBiggerThanValue(now))
              ..orderBy([(m) => OrderingTerm.desc(m.lastShownAt)]))
            .get();
    for (final (index, row) in rows.indexed) {
      final shownAt = now.subtract(Duration(seconds: index + 1));
      await (_db.update(_db.messages)..where((m) => m.id.equals(row.id))).write(
        MessagesCompanion(lastShownAt: Value(shownAt)),
      );
    }
  }

  /// The message shown most recently. On a first launch nothing has been shown
  /// yet, so this picks a message and marks it as shown.
  Future<Message?> currentMessage() async {
    await seedIfEmpty();
    await _addMissingThemes();
    await recordPastSlots();
    return _db.writeTransaction(() async {
      final latest =
          await (_db.select(_db.messages)
                ..where((m) => m.lastShownAt.isNotNull())
                ..orderBy([(m) => OrderingTerm.desc(m.lastShownAt)])
                ..limit(1))
              .getSingleOrNull();
      if (latest != null) return latest.toMessage();

      final id = _picker.pick(await shownStates());
      if (id == null) return null;
      await _markShown(id, _clock());
      return find(id);
    });
  }

  Future<Message?> find(String id) async => (await _findRow(id))?.toMessage();

  /// Returns the message and marks it as shown, unless it already was in this
  /// cycle. Returns null if there is no such message.
  Future<Message?> open(String id) async {
    await _addMissingThemes();
    await recordPastSlots();
    return _db.writeTransaction(() async {
      final row = await _findRow(id);
      if (row == null) return null;
      final highest = _db.messages.shownCount.max();
      final result = await (_db.selectOnly(
        _db.messages,
      )..addColumns([highest])).getSingle();
      final waiting =
          row.lastShownAt == null || row.shownCount < result.read(highest)!;
      if (waiting) await _markShown(id, _clock());
      return row.toMessage();
    });
  }

  /// All favorites, newest first, again after every change to the messages.
  Stream<List<Favorite>> watchFavorites() {
    final query = _db.select(_db.messages)
      ..where((m) => m.favoritedAt.isNotNull());
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          Favorite(message: row.toMessage(), savedAt: row.favoritedAt!),
      ]..sort(Favorite.newestFirst),
    );
  }

  /// Saves the message as a favorite. One that is already saved keeps its time.
  Future<void> saveFavorite(String id, DateTime savedAt) =>
      (_db.update(_db.messages)
            ..where((m) => m.id.equals(id) & m.favoritedAt.isNull()))
          .write(MessagesCompanion(favoritedAt: Value(savedAt)));

  Future<void> removeFavorite(String id) =>
      (_db.update(_db.messages)..where((m) => m.id.equals(id))).write(
        const MessagesCompanion(favoritedAt: Value(null)),
      );

  Future<List<ShownState>> shownStates() async {
    final rows = await _db.select(_db.messages).get();
    return [
      for (final row in rows)
        ShownState(
          id: row.id,
          count: row.shownCount,
          everShown: row.lastShownAt != null,
        ),
    ];
  }

  Future<MessageRow?> _findRow(String id) => (_db.select(
    _db.messages,
  )..where((m) => m.id.equals(id))).getSingleOrNull();

  Future<void> _markShown(String id, DateTime at) {
    return (_db.update(_db.messages)..where((m) => m.id.equals(id))).write(
      MessagesCompanion.custom(
        shownCount: _db.messages.shownCount + const Constant(1),
        lastShownAt: Variable(at),
      ),
    );
  }
}

extension on MessageRow {
  Message toMessage() => Message(
    id: id,
    title: title,
    body: body,
    updatedAt: updatedAt.toUtc(),
    theme: theme,
  );
}
