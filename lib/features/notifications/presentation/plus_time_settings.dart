import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../application/app_refresher.dart';
import '../application/notification_providers.dart';
import '../data/settings_repository.dart';
import '../domain/message_times.dart';
import '../domain/user_settings.dart';

const notSavedSnackBar = SnackBar(
  content: Text('Your choice could not be saved. Please try again.'),
);

/// Runs [save] and says so if the change to the message times wasn't saved.
/// Returns whether it was.
Future<bool> saveMessageTimes(
  BuildContext context,
  Future<void> Function() save, {
  String noTimesLeft =
      'That would leave no times for messages. To stop messages, turn off '
      'notifications.',
}) async {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  try {
    await save();
    return true;
  } on NoMessageTimesException {
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(noTimesLeft)));
    }
  } on Object catch (error, stackTrace) {
    developer.log(
      'Could not save the message times',
      name: 'notifications',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
    if (context.mounted) messenger.showSnackBar(notSavedSnackBar);
  }
  return false;
}

void _showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

String _format(BuildContext context, TimeOfDaySlot time) =>
    TimeOfDay(hour: time.hour, minute: time.minute).format(context);

Future<TimeOfDaySlot?> _pickTime(
  BuildContext context, {
  required TimeOfDaySlot initial,
  required String title,
}) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    helpText: title,
  );
  return picked == null ? null : (hour: picked.hour, minute: picked.minute);
}

/// The user's own message times and quiet hours. Without Plus, both open the
/// Plus screen.
class PlusTimeSettings extends ConsumerWidget {
  const PlusTimeSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    if (settings == null) {
      return const ListTile(title: Text('Loading your choices'));
    }
    if (!settings.plusOwned) {
      return const Column(
        children: [
          _LockedTile(
            icon: Icons.more_time,
            title: 'Your own times',
            description: 'Add times such as 3:33 or 4:44',
          ),
          _LockedTile(
            icon: Icons.bedtime_outlined,
            title: 'Quiet hours',
            description: 'No messages while you sleep',
          ),
        ],
      );
    }
    return Column(
      children: [
        // Only possible if the free schedule changed while Plus was removed.
        if (settings.messageTimes.isEmpty)
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('No messages are planned'),
            subtitle: Text(
              'All your times are in your quiet hours. Change either one to '
              'get messages again.',
            ),
          ),
        for (final time in settings.customTimes)
          _CustomTimeTile(
            key: ValueKey(time),
            time: time,
            quiet: settings.quietHours?.contains(time) ?? false,
          ),
        const _AddTimeTile(),
        const Divider(height: 1),
        _QuietHoursTiles(settings),
      ],
    );
  }
}

class _LockedTile extends StatelessWidget {
  const _LockedTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text('$description. Included with Plus.'),
    trailing: const Icon(Icons.lock_outline),
    // Pushed, so that going back returns here.
    onTap: () => unawaited(context.push('/plus')),
  );
}

class _CustomTimeTile extends ConsumerWidget {
  const _CustomTimeTile({super.key, required this.time, required this.quiet});

  final TimeOfDaySlot time;
  final bool quiet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = _format(context, time);
    return ListTile(
      leading: const Icon(Icons.schedule),
      title: Text(label),
      subtitle: Text(quiet ? 'Not used during quiet hours' : 'Tap to change'),
      trailing: IconButton(
        icon: const Icon(Icons.close),
        tooltip: 'Remove $label',
        onPressed: () => unawaited(
          saveMessageTimes(
            context,
            () => ref
                .read(appRefresherProvider.notifier)
                .changeCustomTimes(remove: time),
          ),
        ),
      ),
      onTap: () => unawaited(_edit(context, ref)),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final picked = await _pickTime(
      context,
      initial: time,
      title: 'Change this time',
    );
    if (picked == null || picked == time || !context.mounted) return;
    await saveMessageTimes(
      context,
      () => ref
          .read(appRefresherProvider.notifier)
          .changeCustomTimes(remove: time, add: picked),
    );
  }
}

class _AddTimeTile extends ConsumerWidget {
  const _AddTimeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    leading: const Icon(Icons.more_time),
    title: const Text('Add your own time'),
    onTap: () => unawaited(_add(context, ref)),
  );

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    List<TimeOfDaySlot> times() =>
        ref.read(settingsProvider).value?.customTimes ?? const [];
    if (times().length >= UserSettings.maxCustomTimes) {
      _showMessage(
        context,
        'You can add up to ${UserSettings.maxCustomTimes} times. Remove one to '
        'add another.',
      );
      return;
    }
    final picked = await _pickTime(
      context,
      initial: (hour: 3, minute: 33),
      title: 'Add a time',
    );
    if (picked == null || !context.mounted) return;
    if (times().contains(picked)) {
      _showMessage(context, 'You already have that time.');
      return;
    }
    await saveMessageTimes(
      context,
      () => ref
          .read(appRefresherProvider.notifier)
          .changeCustomTimes(add: picked),
    );
  }
}

class _QuietHoursTiles extends ConsumerWidget {
  const _QuietHoursTiles(this.settings);

  static const _suggested = QuietHours(
    start: (hour: 22, minute: 0),
    end: (hour: 7, minute: 0),
  );

  final UserSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quietHours = settings.quietHours;
    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.bedtime_outlined),
          title: const Text('Quiet hours'),
          subtitle: const Text('No messages between two times'),
          value: quietHours != null,
          onChanged: (on) => unawaited(
            on ? _choose(context, ref, _suggested) : _save(context, ref, null),
          ),
        ),
        if (quietHours != null)
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(
              '${_format(context, quietHours.start)} to '
              '${_format(context, quietHours.end)}',
            ),
            subtitle: const Text('Tap to change'),
            onTap: () => unawaited(_choose(context, ref, quietHours)),
          ),
      ],
    );
  }

  /// Asks for both times before saving, because the new start with the old end
  /// could cover the whole day.
  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    QuietHours initial,
  ) async {
    final start = await _pickTime(
      context,
      initial: initial.start,
      title: 'Quiet hours start',
    );
    if (start == null || !context.mounted) return;
    final end = await _pickTime(
      context,
      initial: initial.end,
      title: 'Quiet hours end',
    );
    if (end == null || !context.mounted) return;
    if (start == end) {
      _showMessage(
        context,
        'Quiet hours were not changed. Choose a different start and end.',
      );
      return;
    }
    await _save(context, ref, QuietHours(start: start, end: end));
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    QuietHours? quietHours,
  ) => saveMessageTimes(
    context,
    () => ref.read(appRefresherProvider.notifier).setQuietHours(quietHours),
    noTimesLeft:
        'Those quiet hours would leave no times for messages, so they were '
        'not saved.',
  );
}
