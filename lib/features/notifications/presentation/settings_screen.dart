import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/app_refresher.dart';
import '../application/notification_providers.dart';
import '../domain/notification_schedule.dart';
import 'enable_notifications.dart';

/// The schedule choice and the notification status.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    // Plain instead of the sky, so the settings are easy to read.
    backgroundColor: Theme.of(context).colorScheme.surface,
    appBar: AppBar(title: const Text('Settings')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: const [
          _Heading('When messages arrive'),
          _SectionCard(child: _SchedulePicker()),
          _Heading('Notifications'),
          _SectionCard(child: _StatusTiles()),
        ],
      ),
    ),
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Card(margin: EdgeInsets.zero, clipBehavior: .antiAlias, child: child);
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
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
    final selected = ref.watch(settingsProvider).value?.schedule;
    return RadioGroup<NotificationSchedule>(
      groupValue: selected,
      onChanged: (schedule) {
        if (schedule == null) return;
        ref.read(appRefresherProvider.notifier).setSchedule(schedule);
      },
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          spacing: 8,
          children: [
            for (final schedule in NotificationSchedule.values)
              _ScheduleOption(schedule, selected: schedule == selected),
          ],
        ),
      ),
    );
  }
}

/// One schedule. The selected one also has an outline and a bolder title, so it
/// stands out without relying on color.
class _ScheduleOption extends StatelessWidget {
  const _ScheduleOption(this.schedule, {required this.selected});

  final NotificationSchedule schedule;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Merges its texts, so screen readers announce one option with its times.
    return RadioListTile(
      value: schedule,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      tileColor: selected ? colors.secondaryContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(14),
        // Always takes up space, so selecting an option does not move its text.
        side: BorderSide(
          color: selected ? colors.primary : Colors.transparent,
          width: 2,
        ),
      ),
      title: Text(
        _title(schedule),
        style: selected ? const TextStyle(fontWeight: .w700) : null,
      ),
      subtitle: _times(context),
    );
  }

  Widget _times(BuildContext context) {
    String format(TimeOfDaySlot time) =>
        TimeOfDay(hour: time.hour, minute: time.minute).format(context);
    return switch (schedule) {
      .angelTimes => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final time in schedule.times) _TimeChip(format(time)),
          ],
        ),
      ),
      .hourly => Text(
        'On the hour, ${format(schedule.times.first)} to '
        '${format(schedule.times.last)}',
      ),
    };
  }

  static String _title(NotificationSchedule schedule) => switch (schedule) {
    .angelTimes => 'Angel times',
    .hourly => 'Every hour',
  };
}

class _TimeChip extends StatelessWidget {
  const _TimeChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: .circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          text,
          style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurface),
        ),
      ),
    );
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
