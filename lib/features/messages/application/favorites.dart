import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/time/clock.dart';
import '../domain/favorite.dart';
import '../domain/message.dart';
import 'message_providers.dart';

part 'favorites.g.dart';

/// A change that is still being stored. [favorite] is null for a removal.
class _Change {
  _Change(this.favorite);

  final Favorite? favorite;
}

/// The user's favorites, newest first. Every heart and the Favorites screen
/// read this list, so they always agree.
///
/// Changes appear here at once and are then stored. If that fails, the change
/// is taken back and the method throws.
@Riverpod(keepAlive: true)
class Favorites extends _$Favorites {
  List<Favorite> _stored = const [];
  final Map<String, _Change> _changes = {};
  Future<void> _lastWrite = Future.value();

  @override
  Stream<List<Favorite>> build() =>
      ref.watch(messageRepositoryProvider).watchFavorites().map((stored) {
        _stored = stored;
        return _withChanges();
      });

  Future<void> save(Message message) =>
      restore(Favorite(message: message, savedAt: _nextTime()));

  /// Puts back a removed favorite at its old place.
  Future<void> restore(Favorite favorite) {
    final id = favorite.message.id;
    final repository = ref.read(messageRepositoryProvider);
    return _change(
      id,
      _Change(favorite),
      () => repository.saveFavorite(id, favorite.savedAt),
    );
  }

  Future<void> remove(String id) {
    final repository = ref.read(messageRepositoryProvider);
    return _change(id, _Change(null), () => repository.removeFavorite(id));
  }

  /// Now, or just after the newest favorite if that isn't earlier. Times are
  /// stored in whole seconds, and the device clock may have been ahead.
  DateTime _nextTime() {
    final now = ref
        .read(clockProvider)()
        .copyWith(millisecond: 0, microsecond: 0);
    final newest = state.value?.firstOrNull?.savedAt;
    return newest == null || newest.isBefore(now)
        ? now
        : newest.add(const Duration(seconds: 1));
  }

  Future<void> _change(
    String id,
    _Change change,
    Future<void> Function() write,
  ) async {
    _changes[id] = change;
    state = AsyncData(_withChanges());
    // One at a time, so that quick taps are stored in order.
    final stored = _lastWrite.then((_) => write());
    _lastWrite = stored.then((_) {}, onError: (_) {});
    try {
      await stored;
      // The database now reports the new list.
      if (identical(_changes[id], change)) _changes.remove(id);
    } catch (_) {
      if (identical(_changes[id], change)) {
        _changes.remove(id);
        if (ref.mounted) state = AsyncData(_withChanges());
      }
      rethrow;
    }
  }

  List<Favorite> _withChanges() => [
    for (final favorite in _stored)
      if (!_changes.containsKey(favorite.message.id)) favorite,
    for (final change in _changes.values) ?change.favorite,
  ]..sort(Favorite.newestFirst);
}
