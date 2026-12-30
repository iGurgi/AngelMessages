import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/sky_background.dart';
import '../application/message_providers.dart';
import 'favorite_button.dart';
import 'message_view.dart';
import 'share_message_button.dart';

/// The full text of one message, opened from a notification or the favorites.
class MessageScreen extends ConsumerWidget {
  const MessageScreen({super.key, required this.messageId})
    : _isFavorite = false;

  /// Opens a favorite, which doesn't count as showing the message.
  const MessageScreen.favorite(this.messageId, {super.key})
    : _isFavorite = true;

  final String messageId;
  final bool _isFavorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = _isFavorite
        ? favoriteMessageProvider(messageId)
        : openedMessageProvider(messageId);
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
          action: FavoriteButton(message: message),
        ),
      ),
    );
  }
}
