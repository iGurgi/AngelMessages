import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/message_providers.dart';
import '../domain/message.dart';

/// Shares the message on screen. Takes no space until [message] has loaded.
class ShareMessageButton extends ConsumerWidget {
  const ShareMessageButton({super.key, required this.message});

  final AsyncValue<Message?> message;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (message) {
    // The same condition as MessageView, so this shares what it shows.
    AsyncValue(value: final message?) => IconButton(
      icon: Icon(Icons.adaptive.share),
      tooltip: 'Share message',
      onPressed: () => _share(context, ref, message),
    ),
    _ => const SizedBox.shrink(),
  };

  Future<void> _share(
    BuildContext context,
    WidgetRef ref,
    Message message,
  ) async {
    // The button may be gone once the share sheet closes.
    final messenger = ScaffoldMessenger.of(context);
    final button = context.findRenderObject()! as RenderBox;
    try {
      await ref
          .read(messageSharerProvider)
          .share(
            message,
            origin: button.localToGlobal(Offset.zero) & button.size,
          );
    } catch (error, stackTrace) {
      developer.log(
        'Could not share a message',
        name: 'message_sharing',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      if (!messenger.mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Your message could not be shared.')),
      );
    }
  }
}
