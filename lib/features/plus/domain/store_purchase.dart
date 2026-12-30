enum StorePurchaseState {
  owned,

  /// Waiting for a payment or a parent's approval. Unlocks nothing yet.
  pending,
  cancelled,
  failed,

  /// The store confirmed that the money was returned.
  refunded,
}

/// What the store says about a purchase of Plus.
class StorePurchase {
  const StorePurchase(this.state, {this.confirm});

  final StorePurchaseState state;

  /// Tells the store that the purchase was handled, or null if it already
  /// knows. Google refunds purchases that aren't confirmed within 3 days.
  final Future<void> Function()? confirm;
}

/// The store can't be reached, or doesn't offer Plus.
class StoreUnavailableException implements Exception {
  const StoreUnavailableException([this.reason]);

  final Object? reason;

  @override
  String toString() => 'StoreUnavailableException: $reason';
}
