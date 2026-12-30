import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/app_refresher.dart';
import '../application/notification_providers.dart';

/// Explains notifications, then shows the system permission prompt. On Android
/// this also offers exact timing, which is a separate system setting.
Future<void> enableNotifications(BuildContext context, WidgetRef ref) async {
  // The widget that started this may be gone once permission is granted.
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context, rootNavigator: true);

  final accepted = await _confirm(
    context,
    title: 'Messages at meaningful times',
    text:
        'Angel Messages sends you an inspirational message at each time in '
        'your schedule. Your device will ask for permission next.',
    confirm: 'Continue',
  );
  if (!accepted) return;

  final granted = await container
      .read(appRefresherProvider.notifier)
      .requestPermission();
  if (!granted) return;

  final gateway = container.read(notificationGatewayProvider);
  final status = await gateway.status();
  if (status.exact || !navigator.mounted) return;
  final wantsExact = await _confirm(
    navigator.context,
    title: 'Arrive right on time',
    text:
        'Your device may deliver messages late unless you allow alarms and '
        'reminders for Angel Messages.',
    confirm: 'Open settings',
  );
  if (wantsExact) await gateway.requestExactTiming();
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String confirm,
}) async {
  final result = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) => AlertDialog.adaptive(
      // Large text may not fit on a small screen.
      scrollable: true,
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Not now'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
