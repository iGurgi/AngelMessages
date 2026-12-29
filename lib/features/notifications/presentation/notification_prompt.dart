import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/app_refresher.dart';
import '../application/notification_providers.dart';
import 'enable_notifications.dart';

/// Offers notifications until the user has answered once.
class NotificationPrompt extends ConsumerWidget {
  const NotificationPrompt({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    final status = ref.watch(notificationStatusProvider).value;
    if (settings == null ||
        status == null ||
        status.enabled ||
        settings.permissionRequested ||
        settings.promptDismissed) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    // Fainter than the message card, so the message stays the focus.
    return Card(
      margin: EdgeInsets.zero,
      color: theme.cardTheme.color?.withValues(alpha: 0.8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 12,
          children: [
            Text(
              'Would you like messages to find you at meaningful times?',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            OverflowBar(
              alignment: .center,
              overflowAlignment: .center,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: ref
                      .read(appRefresherProvider.notifier)
                      .dismissPrompt,
                  child: const Text('Not now'),
                ),
                FilledButton.tonal(
                  onPressed: () => enableNotifications(context, ref),
                  child: const Text('Turn on notifications'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
