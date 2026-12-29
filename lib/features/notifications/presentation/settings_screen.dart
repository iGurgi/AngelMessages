import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/sky_background.dart';
import '../application/app_refresher.dart';
import '../application/notification_providers.dart';
import '../domain/notification_schedule.dart';
import 'enable_notifications.dart';

/// The schedule choice and the notification status.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => SkyBackground(
    child: Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          children: const [
            _Heading('When messages arrive'),
            _SchedulePicker(),
            _Heading('Notifications'),
            _StatusTiles(),
          ],
        ),
      ),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _SchedulePicker extends ConsumerWidget {
  const _SchedulePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RadioGroup<NotificationSchedule>(
      groupValue: ref.watch(settingsProvider).value?.schedule,
      onChanged: (schedule) {
        if (schedule == null) return;
        ref.read(appRefresherProvider.notifier).setSchedule(schedule);
      },
      child: Column(
        children: [
          for (final schedule in NotificationSchedule.values)
            RadioListTile(
              value: schedule,
              title: Text(_title(schedule)),
              subtitle: Text(_describe(context, schedule)),
            ),
        ],
      ),
    );
  }

  static String _title(NotificationSchedule schedule) => switch (schedule) {
    .angelTimes => 'Angel times',
    .hourly => 'Every hour',
  };

  static String _describe(BuildContext context, NotificationSchedule schedule) {
    String format(TimeOfDaySlot time) =>
        TimeOfDay(hour: time.hour, minute: time.minute).format(context);
    return switch (schedule) {
      .angelTimes => schedule.times.map(format).join(', '),
      .hourly =>
        'On the hour, ${format(schedule.times.first)} to '
            '${format(schedule.times.last)}',
    };
  }
}

class _StatusTiles extends ConsumerWidget {
  const _StatusTiles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(notificationStatusProvider).value;
    final settings = ref.watch(settingsProvider).value;
    if (status == null || settings == null) {
      return const ListTile(title: Text('Checking status'));
    }

    final gateway = ref.read(notificationGatewayProvider);
    if (!status.enabled) {
      // The system shows its prompt only once, so after that the user has to
      // change the setting there.
      final canAsk = !settings.permissionRequested;
      return ListTile(
        leading: const Icon(Icons.notifications_off_outlined),
        title: const Text('Notifications are off'),
        subtitle: Text(
          canAsk ? 'Tap to turn them on' : 'Tap to open system settings',
        ),
        onTap: canAsk
            ? () => enableNotifications(context, ref)
            : gateway.openSystemSettings,
      );
    }
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: const Text('Notifications are on'),
          subtitle: const Text('Tap to open system settings'),
          onTap: gateway.openSystemSettings,
        ),
        if (!status.exact)
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Messages may arrive late'),
            subtitle: const Text('Tap to allow exact timing'),
            onTap: gateway.requestExactTiming,
          ),
      ],
    );
  }
}
