import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/sky_background.dart';
import '../../notifications/presentation/notification_prompt.dart';
import '../application/message_providers.dart';
import 'favorite_button.dart';
import 'message_view.dart';
import 'share_message_button.dart';

/// The home screen, with the current message.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SkyBackground(
    child: Scaffold(
      appBar: AppBar(
        // Shrinks large text to fit between the buttons on a small phone.
        title: const FittedBox(fit: .scaleDown, child: Text('Angel Messages')),
        leading: IconButton(
          icon: const Icon(Icons.favorite_border),
          tooltip: 'Favorites',
          onPressed: () => context.go('/favorites'),
        ),
        actions: [
          ShareMessageButton(message: ref.watch(currentMessageProvider)),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: MessageView(
        message: ref.watch(currentMessageProvider),
        onRetry: () => ref.invalidate(currentMessageProvider),
        action: FavoriteButton(message: ref.watch(currentMessageProvider)),
        footer: const NotificationPrompt(),
      ),
    ),
  );
}
