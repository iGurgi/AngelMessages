import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../messages/application/message_providers.dart';
import '../../messages/domain/message_sync_result.dart';
import '../application/app_refresher.dart';
import '../application/notification_providers.dart';
import '../domain/message_times.dart';
import '../domain/notification_schedule.dart';
import '../domain/theme_choice.dart';
import 'enable_notifications.dart';
import 'plus_time_settings.dart';

/// The schedule choice, the user's own times and quiet hours, the notification
/// status, the check for new messages, the theme choice and the way to Plus.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    // Plain instead of the sky, so the settings are easy to read.
    backgroundColor: Theme.of(context).colorScheme.surface,
    appBar: AppBar(title: const Text('Settings')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const _Heading('When messages arrive'),
          const _SectionCard(child: _SchedulePicker()),
          const SizedBox(height: 8),
          const _SectionCard(child: PlusTimeSettings()),
          const _Heading('Notifications'),
          const _SectionCard(child: _StatusTiles()),
          // Without an address there is nothing to download.
          if (ref.watch(messageApiProvider) != null) ...const [
            _Heading('Messages'),
            _SectionCard(child: _MessageCheckTile()),
          ],
          const _Heading('Appearance'),
          const _SectionCard(child: _ThemePicker()),
          const _Heading('Extras'),
          const _SectionCard(child: _PlusTile()),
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

class _SchedulePicker extends ConsumerStatefulWidget {
  const _SchedulePicker();

  @override
  ConsumerState<_SchedulePicker> createState() => _SchedulePickerState();
}

class _SchedulePickerState extends ConsumerState<_SchedulePicker> {
  /// What the user picked on this screen. Saving also refills the queue, which
  /// takes a moment, and a quick second tap has to build on the first.
  NotificationSchedule? _picked;

  @override
  Widget build(BuildContext context) {
    // Without Plus, a stored choice may no longer apply.
    ref.listen(settingsProvider.select((s) => s.value?.plusOwned), (_, _) {
      setState(() => _picked = null);
    });
    final stored = ref.watch(settingsProvider).value?.activeSchedule;
    final selected = _picked ?? stored;
    String format(TimeOfDaySlot time) =>
        TimeOfDay(hour: time.hour, minute: time.minute).format(context);
    Widget option(
      NotificationSchedule schedule, {
      required String title,
      required Widget times,
    }) => _ScheduleOption(
      title: title,
      times: times,
      selected: selected?.includes(schedule) ?? false,
      onChanged: (on) => _select(selected, schedule, on: on),
    );

    final hourly = NotificationSchedule.hourly.times;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        spacing: 8,
        children: [
          option(
            .angelTimes,
            title: 'Angel times',
            times: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final time in NotificationSchedule.angelTimes.times)
                    _TimeChip(format(time)),
                ],
              ),
            ),
          ),
          option(
            .hourly,
            title: 'Every hour',
            times: Text(
              'On the hour, ${format(hourly.first)} to ${format(hourly.last)}',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _select(
    NotificationSchedule? current,
    NotificationSchedule option, {
    required bool on,
  }) async {
    // Still loading.
    if (current == null) return;
    final schedule = current.withOption(option, on: on);
    setState(() => _picked = schedule);
    final saved = await saveMessageTimes(
      context,
      () => ref.read(appRefresherProvider.notifier).setSchedule(schedule),
      noTimesLeft: _noTimesLeft(),
    );
    // Not saved, so show the stored choice again.
    if (!saved && mounted) setState(() => _picked = null);
  }

  String _noTimesLeft() => ref.read(settingsProvider).value?.plusOwned ?? false
      ? 'Keep at least one schedule or time on, outside your quiet hours. To '
            'stop messages, turn off notifications.'
      : 'Keep at least one schedule on. To stop messages, turn off '
            'notifications.';
}

/// The outline of a selected option. It always takes up space, so selecting an
/// option does not move its text.
ShapeBorder _optionShape(ColorScheme colors, {required bool selected}) =>
    RoundedRectangleBorder(
      borderRadius: .circular(14),
      side: BorderSide(
        color: selected ? colors.primary : Colors.transparent,
        width: 2,
      ),
    );

/// One schedule. A selected one also has an outline and a bolder title, so it
/// stands out without relying on color.
class _ScheduleOption extends StatelessWidget {
  const _ScheduleOption({
    required this.title,
    required this.times,
    required this.selected,
    required this.onChanged,
  });

  final String title;
  final Widget times;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Merges its texts, so screen readers announce one option with its times.
    return CheckboxListTile(
      value: selected,
      onChanged: (on) => onChanged(on ?? false),
      controlAffinity: .leading,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      tileColor: selected ? colors.secondaryContainer : null,
      shape: _optionShape(colors, selected: selected),
      title: Text(
        title,
        style: selected ? const TextStyle(fontWeight: .w700) : null,
      ),
      subtitle: times,
    );
  }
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

class _ThemePicker extends ConsumerWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final selected = ref.watch(settingsProvider).value?.theme;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: RadioGroup<ThemeChoice>(
        groupValue: selected,
        onChanged: (choice) {
          if (choice != null) unawaited(_select(context, ref, choice));
        },
        child: Column(
          spacing: 8,
          children: [
            for (final (choice, title) in const [
              (ThemeChoice.system, 'Same as device'),
              (ThemeChoice.light, 'Light'),
              (ThemeChoice.dark, 'Dark'),
            ])
              RadioListTile<ThemeChoice>(
                value: choice,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                tileColor: choice == selected
                    ? colors.secondaryContainer
                    : null,
                shape: _optionShape(colors, selected: choice == selected),
                title: Text(
                  title,
                  style: choice == selected
                      ? const TextStyle(fontWeight: .w700)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    ThemeChoice choice,
  ) async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    try {
      await ref.read(appRefresherProvider.notifier).setTheme(choice);
    } on Object catch (error, stackTrace) {
      developer.log(
        'Could not save the theme',
        name: 'theme',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      if (!context.mounted) return;
      messenger.showSnackBar(notSavedSnackBar);
    }
  }
}

class _PlusTile extends ConsumerWidget {
  const _PlusTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = ref.watch(settingsProvider).value?.plusOwned ?? false;
    return ListTile(
      leading: const Icon(Icons.auto_awesome),
      title: const Text('Angel Messages Plus'),
      subtitle: Text(owned ? 'Unlocked' : 'A one-time purchase'),
      trailing: const Icon(Icons.chevron_right),
      // Pushed, so that going back returns here.
      onTap: () => unawaited(context.push('/plus')),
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

/// Downloads new messages when tapped, and shows when that last happened.
class _MessageCheckTile extends ConsumerStatefulWidget {
  const _MessageCheckTile();

  @override
  ConsumerState<_MessageCheckTile> createState() => _MessageCheckTileState();
}

class _MessageCheckTileState extends ConsumerState<_MessageCheckTile>
    with AutomaticKeepAliveClientMixin {
  bool _checking = false;

  /// Scrolling the row away during a check must not lose its result.
  @override
  bool get wantKeepAlive => _checking;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final settings = ref.watch(settingsProvider).value;
    final status = _checking
        ? 'Checking for new messages…'
        : settings == null
        ? null
        : _lastDownload(settings.lastSyncedAt);
    return Semantics(
      // Announces the progress. The snack bar announces the result.
      liveRegion: _checking,
      child: ListTile(
        enabled: !_checking,
        leading: _checking
            ? const ExcludeSemantics(
                child: SizedBox.square(
                  dimension: 24,
                  child: Padding(
                    padding: EdgeInsets.all(2),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            : const Icon(Icons.refresh),
        title: const Text('Check for new messages'),
        subtitle: status == null
            ? null
            : Text(
                status,
                // Not dimmed with the rest of the row, so it is easy to read.
                style: _checking
                    ? TextStyle(color: Theme.of(context).colorScheme.onSurface)
                    : null,
              ),
        onTap: _check,
      ),
    );
  }

  String _lastDownload(DateTime? at) {
    if (at == null) return 'Not downloaded yet';
    final local = at.toLocal();
    final date = MaterialLocalizations.of(context).formatShortDate(local);
    final time = TimeOfDay.fromDateTime(local).format(context);
    return 'Last downloaded $date at $time';
  }

  Future<void> _check() async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    _setChecking(true);
    MessageSyncResult result;
    try {
      result = await ref.read(appRefresherProvider.notifier).checkForMessages();
    } on Object catch (error, stackTrace) {
      developer.log(
        'Could not check for messages',
        name: 'message_sync',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      result = const SyncFailed();
    }
    if (!mounted) return;
    _setChecking(false);
    messenger.showSnackBar(SnackBar(content: Text(_describe(result))));
  }

  void _setChecking(bool checking) {
    setState(() => _checking = checking);
    updateKeepAlive();
  }

  static String _describe(MessageSyncResult result) => switch (result) {
    MessagesUpdated(newMessages: 0) ||
    SyncNotDue() => 'Your messages are up to date.',
    MessagesUpdated(newMessages: 1) =>
      "1 new message added. It'll arrive over the coming days.",
    MessagesUpdated(:final newMessages) =>
      "$newMessages new messages added. They'll arrive over the coming days.",
    SyncOffline() => "You're offline. Please try again when you're connected.",
    SyncNotConfigured() ||
    SyncFailed() => "Couldn't check for messages. Please try again later.",
  };
}
