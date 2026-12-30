import 'dart:ui';

import 'package:share_plus/share_plus.dart';

import '../domain/message.dart';

/// Sends messages to other apps.
abstract interface class MessageSharer {
  /// Opens the share sheet and completes when it closes, whether or not the
  /// user shared anything. Throws if it can't open.
  ///
  /// [origin] is the global position the sheet points to on iPad.
  Future<void> share(Message message, {Rect? origin});
}

class SystemMessageSharer implements MessageSharer {
  const SystemMessageSharer();

  @override
  Future<void> share(Message message, {Rect? origin}) async {
    await SharePlus.instance.share(
      ShareParams(
        text: '${message.title}\n\n${message.body}',
        // iOS rejects an empty subject.
        subject: message.title.isEmpty ? null : message.title,
        sharePositionOrigin: origin,
      ),
    );
  }
}
