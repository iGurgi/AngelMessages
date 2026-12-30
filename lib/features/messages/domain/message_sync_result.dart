/// How a check for new messages ended.
sealed class MessageSyncResult {
  const MessageSyncResult();
}

/// The published messages were downloaded and stored.
final class MessagesUpdated extends MessageSyncResult {
  const MessagesUpdated({required this.newMessages});

  /// How many of them were not on this device yet. Corrections do not count.
  final int newMessages;
}

/// The last download was too recent for another automatic one.
final class SyncNotDue extends MessageSyncResult {
  const SyncNotDue();
}

/// The app was built without an API address.
final class SyncNotConfigured extends MessageSyncResult {
  const SyncNotConfigured();
}

final class SyncOffline extends MessageSyncResult {
  const SyncOffline();
}

final class SyncFailed extends MessageSyncResult {
  const SyncFailed();
}
