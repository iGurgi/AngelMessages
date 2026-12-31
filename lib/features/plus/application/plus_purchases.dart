import 'dart:async';
import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../home_widget/application/widget_updater.dart';
import '../../notifications/application/app_refresher.dart';
import '../../notifications/application/notification_providers.dart';
import '../data/store_gateway.dart';
import '../domain/plus_status.dart';
import '../domain/store_purchase.dart';

part 'plus_purchases.g.dart';

@Riverpod(keepAlive: true)
StoreGateway storeGateway(Ref ref) => InAppPurchaseGateway();

/// The store's own localized price of Plus.
@riverpod
Future<String> plusPrice(Ref ref) => ref
    .watch(storeGatewayProvider)
    .loadPrice()
    .timeout(const Duration(seconds: 15));

/// Buys and restores Plus, and stores whether it is owned. Reading this starts
/// listening to the store.
///
/// Only a purchase the store reports as completed unlocks Plus, and only one it
/// reports as refunded removes it. An empty or failed answer changes nothing.
@Riverpod(keepAlive: true)
class PlusPurchases extends _$PlusPurchases {
  /// Counts completed purchases, to notice one that arrives during a check.
  int _unlocks = 0;

  @override
  PlusStatus build() {
    final updates = ref
        .watch(storeGatewayProvider)
        .updates
        .listen(
          (purchase) => unawaited(_onUpdate(purchase)),
          onError: (Object error, StackTrace stackTrace) =>
              _log('The store reported an error', error, stackTrace),
        );
    ref.onDispose(updates.cancel);
    return const PlusStatus();
  }

  /// Looks for purchases that were approved, refunded or left unconfirmed while
  /// the app was closed. Never asks the user to sign in.
  Future<void> check() async {
    try {
      await _check(ref.read(storeGatewayProvider).purchases);
    } on Object catch (error, stackTrace) {
      // The saved status keeps working.
      _log('Could not check purchases', error, stackTrace);
    }
  }

  Future<void> buy() async {
    if (state.running != null) return;
    state = const PlusStatus(running: .buying);
    try {
      await ref.read(storeGatewayProvider).buy();
    } on Object catch (error, stackTrace) {
      _log('Could not start the purchase', error, stackTrace);
      if (ref.mounted) await _onFailure();
    }
    // The result may still be on its way, but the store's sheet has been shown.
    _finish();
  }

  /// May ask the user to sign in to the store.
  Future<void> restore() async {
    if (state.running != null) return;
    state = const PlusStatus(running: .restoring);
    try {
      final found = await _check(ref.read(storeGatewayProvider).restore);
      if (!found) _notify(.nothingToRestore);
    } on Object catch (error, stackTrace) {
      _log('Could not restore purchases', error, stackTrace);
      _notify(.restoreFailed);
    }
    _finish();
  }

  /// Forgets the result of an earlier attempt. A pending purchase stays.
  void clearResult() {
    if (state.running == null && state.notice != .pending) {
      state = const PlusStatus();
    }
  }

  Future<void> _onUpdate(StorePurchase purchase) async {
    switch (purchase.state) {
      case .owned:
        await _apply([purchase]);
      case .pending:
        _notify(.pending);
      case .cancelled:
        break;
      case .failed:
        await _onFailure();
      case .refunded:
        // Plus may have been bought again since, so look at every purchase.
        await check();
        await _confirm(purchase);
    }
  }

  /// Buying Plus again fails in the store when it is already owned or pending,
  /// so ask before calling it a failure.
  Future<void> _onFailure() async {
    var found = false;
    try {
      found = await _check(ref.read(storeGatewayProvider).purchases);
    } on Object catch (error, stackTrace) {
      _log('Could not check purchases', error, stackTrace);
    }
    if (!found) _notify(.purchaseFailed);
  }

  /// Returns whether an owned or pending purchase was found.
  Future<bool> _check(Future<List<StorePurchase>> Function() read) async {
    final unlocks = _unlocks;
    final before = state;
    final purchases = await read();
    if (!ref.mounted) return false;
    final found = await _apply(purchases, outdated: unlocks != _unlocks);
    // A purchase that became pending after the store was asked changes the
    // state, and must stay.
    if (!found &&
        ref.mounted &&
        identical(state, before) &&
        before.notice == .pending &&
        ref.read(storeGatewayProvider).listsPending) {
      state = PlusStatus(running: before.running);
    }
    return found;
  }

  /// If [outdated], a purchase was completed after the store was asked, so a
  /// refund among [purchases] must be of an earlier one.
  Future<bool> _apply(
    List<StorePurchase> purchases, {
    bool outdated = false,
  }) async {
    bool has(StorePurchaseState state) =>
        purchases.any((p) => p.state == state);

    final owned = has(.owned);
    if (owned || (has(.refunded) && !outdated)) {
      if (owned) _unlocks++;
      try {
        await _save(owned: owned);
      } on Object catch (error, stackTrace) {
        // Left unconfirmed, so the next check tries again.
        _log('Could not save the purchase', error, stackTrace);
        if (owned) _notify(.notSaved);
        return owned;
      }
      if (owned && ref.mounted) state = PlusStatus(running: state.running);
    }
    for (final purchase in purchases) {
      await _confirm(purchase);
    }
    if (owned) return true;
    if (has(.pending)) {
      _notify(.pending);
      return true;
    }
    return false;
  }

  Future<void> _save({required bool owned}) async {
    final settings = ref.read(settingsRepositoryProvider);
    final before = await settings.load();
    if (before.plusOwned == owned) return;
    await settings.setPlusOwned(owned);
    if (!ref.mounted) return;
    ref.invalidate(settingsProvider);
    if (before.schedule == .none ||
        before.customTimes.isNotEmpty ||
        before.quietHours != null) {
      // Choices made with Plus start or stop applying. Also updates the widgets.
      unawaited(ref.read(appRefresherProvider.notifier).refresh());
    } else {
      unawaited(ref.read(widgetUpdaterProvider).update());
    }
  }

  Future<void> _confirm(StorePurchase purchase) async {
    try {
      await purchase.confirm?.call();
    } on Object catch (error, stackTrace) {
      // The next check tries again.
      _log('Could not confirm a purchase', error, stackTrace);
    }
  }

  void _notify(PlusNotice notice) {
    if (ref.mounted) state = PlusStatus(running: state.running, notice: notice);
  }

  void _finish() {
    if (ref.mounted) state = PlusStatus(notice: state.notice);
  }

  static void _log(String message, Object error, StackTrace stackTrace) =>
      developer.log(
        message,
        name: 'plus',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
}
