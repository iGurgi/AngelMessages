import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/sky_background.dart';
import '../application/message_providers.dart';
import 'message_view.dart';
import 'share_message_button.dart';

/// The full text of one message, opened from a notification.
class MessageScreen extends ConsumerWidget {
  const MessageScreen({super.key, required this.messageId});

  final String messageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = openedMessageProvider(messageId);
    final message = ref.watch(provider);
    return SkyBackground(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Message'),
          actions: [ShareMessageButton(message: message)],
        ),
        body: MessageView(
          message: message,
          onRetry: () => ref.invalidate(provider),
        ),
      ),
    );
  }
}
