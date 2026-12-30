enum PlusAction { buying, restoring }

/// Something the Plus screen has to tell the user.
enum PlusNotice {
  /// The purchase waits for a payment or a parent's approval.
  pending,
  purchaseFailed,

  /// The purchase worked, but could not be stored on the device.
  notSaved,
  nothingToRestore,
  restoreFailed,
}

/// What is happening with the purchase. Whether Plus is owned is stored in the
/// settings instead, so that it is known offline.
class PlusStatus {
  const PlusStatus({this.running, this.notice});

  final PlusAction? running;
  final PlusNotice? notice;
}
