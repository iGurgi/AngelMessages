import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/sky_background.dart';
import '../../notifications/application/notification_providers.dart';
import '../application/plus_purchases.dart';
import '../domain/plus_feature.dart';
import '../domain/plus_status.dart';

/// What Plus includes, and how to buy or restore it.
class PlusScreen extends ConsumerStatefulWidget {
  const PlusScreen({super.key});

  @override
  ConsumerState<PlusScreen> createState() => _PlusScreenState();
}

class _PlusScreenState extends ConsumerState<PlusScreen> {
  @override
  void initState() {
    super.initState();
    // Providers can't be changed while the screen is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(plusPurchasesProvider.notifier).clearResult();
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    return SkyBackground(
      child: Scaffold(
        appBar: AppBar(
          // Shrinks large text to fit beside the back button on a small phone.
          title: const FittedBox(
            fit: .scaleDown,
            child: Text('Angel Messages Plus'),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const _Included(),
              const SizedBox(height: 24),
              // Neither offers nor hides the purchase until that is known.
              if (settings.value?.plusOwned case final owned?)
                owned ? const _Owned() : const _Offer()
              else if (settings.hasError)
                _SettingsError(
                  onRetry: settings.isLoading
                      ? null
                      : () => ref.invalidate(settingsProvider),
                )
              else
                const Center(child: CircularProgressIndicator.adaptive()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Included extends StatelessWidget {
  const _Included();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      semanticContainer: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: .stretch,
          spacing: 16,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 40,
              color: theme.colorScheme.secondary,
            ),
            Text(
              'Plus unlocks extras with a single purchase. There is no '
              'subscription and no account.',
              style: theme.textTheme.bodyLarge,
              textAlign: .center,
            ),
            if (plusFeatures.isEmpty)
              Text(
                'No extras are ready yet. They will be listed here as they '
                'are added.',
                style: theme.textTheme.bodyLarge,
                textAlign: .center,
              ),
            for (final feature in plusFeatures)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check),
                title: Text(feature.title),
                subtitle: Text(feature.description),
              ),
            Text(
              'Everything you already use stays free, including sharing, both '
              'schedules, and the light and dark looks.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Owned extends StatelessWidget {
  const _Owned();

  @override
  Widget build(BuildContext context) => const _Note(
    icon: Icons.check_circle_outline,
    text: 'Plus is unlocked. Thank you for your support!',
  );
}

class _SettingsError extends StatelessWidget {
  const _SettingsError({required this.onRetry});

  /// Null while trying again.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 12,
    children: [
      const _Note(
        icon: Icons.info_outline,
        text: "Your settings couldn't be loaded. Please try again.",
      ),
      FilledButton(
        onPressed: onRetry,
        child: _ButtonLabel('Try again', busy: onRetry == null),
      ),
    ],
  );
}

class _Offer extends ConsumerWidget {
  const _Offer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(plusPurchasesProvider);
    final purchases = ref.read(plusPurchasesProvider.notifier);
    final price = ref.watch(plusPriceProvider);
    final idle = status.running == null;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 12,
      children: [
        if (status.notice case final notice?)
          _Note(
            icon: notice == .pending
                ? Icons.hourglass_empty
                : Icons.info_outline,
            text: _describe(notice),
          ),
        ...switch (price) {
          AsyncValue(value: final price?) => [
            FilledButton(
              onPressed: idle ? () => unawaited(purchases.buy()) : null,
              child: _ButtonLabel(
                'Buy for $price',
                busy: status.running == .buying,
              ),
            ),
          ],
          AsyncValue(hasError: true) => [
            const _Note(
              icon: Icons.cloud_off_outlined,
              text:
                  "The store can't be reached right now, so Plus can't be "
                  'bought. Check your connection and try again. The rest of '
                  'the app works as usual.',
            ),
            FilledButton(
              onPressed: price.isLoading
                  ? null
                  : () => ref.invalidate(plusPriceProvider),
              child: _ButtonLabel('Try again', busy: price.isLoading),
            ),
          ],
          _ => const [Center(child: CircularProgressIndicator.adaptive())],
        },
        TextButton(
          onPressed: idle ? () => unawaited(purchases.restore()) : null,
          child: _ButtonLabel(
            'Restore Purchase',
            busy: status.running == .restoring,
          ),
        ),
      ],
    );
  }

  static String _describe(PlusNotice notice) => switch (notice) {
    .pending =>
      'Your purchase is waiting for approval. Plus unlocks as soon as it is '
          'approved.',
    .purchaseFailed => "The purchase couldn't be completed. Please try again.",
    .notSaved =>
      "Your purchase worked, but couldn't be saved on this device. Tap "
          'Restore Purchase to try again.',
    .nothingToRestore =>
      'No purchase was found. Check that you are signed in to the store with '
          'the account you used to buy Plus.',
    .restoreFailed => "Your purchase couldn't be checked. Please try again.",
  };
}

/// Shows progress beside the text while [busy].
class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(this.text, {required this.busy});

  final String text;
  final bool busy;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: .center,
    mainAxisSize: .min,
    spacing: 12,
    children: [
      if (busy)
        SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            semanticsLabel: 'Please wait',
          ),
        ),
      Flexible(child: Text(text, textAlign: .center)),
    ],
  );
}

/// A short text that screen readers announce when it appears.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Card(
      margin: EdgeInsets.zero,
      child: ListTile(leading: Icon(icon), title: Text(text)),
    ),
  );
}
