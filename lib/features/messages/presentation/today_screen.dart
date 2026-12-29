import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/sky_background.dart';
import '../../notifications/presentation/notification_prompt.dart';
import '../application/message_providers.dart';
import 'message_view.dart';

/// The home screen, with the current message.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SkyBackground(
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Angel Messages'),
        actions: [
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
        footer: const NotificationPrompt(),
      ),
    ),
  );
}
