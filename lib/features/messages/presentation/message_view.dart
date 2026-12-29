import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/message.dart';

/// Shows a message in full on a card, or its loading, error and empty states.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.message,
    required this.onRetry,
    this.footer,
  });

  final AsyncValue<Message?> message;
  final VoidCallback onRetry;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final content = switch (message) {
      AsyncValue(value: final message?) => _Entrance(
        // Refreshing the same message keeps the key, so it does not replay.
        key: ValueKey(message.id),
        child: _MessageText(message),
      ),
      AsyncValue(hasError: true) => _Notice(
        text: 'Your message could not be loaded.',
        onRetry: onRetry,
      ),
      AsyncValue(isLoading: true) => const CircularProgressIndicator.adaptive(),
      _ => _Notice(text: 'There are no messages yet.', onRetry: onRetry),
    };
    final margin = _hasLargeText(context) ? 12.0 : 24.0;
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: margin, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth - 2 * margin,
              minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: .center,
              spacing: 24,
              children: [
                _MessageCard(child: content),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Large text needs the width, or words break in the middle.
bool _hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.5;

/// The softly glowing card behind the message.
class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 12,
      shadowColor: colors.primary.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: .circular(28),
        side: BorderSide(color: colors.outlineVariant),
      ),
      // Keeps the title a heading of its own for screen readers.
      semanticContainer: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _hasLargeText(context) ? 8 : 24,
          vertical: 40,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Column(spacing: 24, children: [const _Ornament(), child]),
        ),
      ),
    );
  }
}

/// A small gold star between two fading lines.
class _Ornament extends StatelessWidget {
  const _Ornament();

  @override
  Widget build(BuildContext context) {
    final gold = Theme.of(context).colorScheme.secondary;
    Widget line(List<Color> colors) => SizedBox(
      width: 40,
      height: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
      ),
    );
    final clear = gold.withValues(alpha: 0);
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: .center,
        spacing: 12,
        children: [
          line([clear, gold]),
          Icon(Icons.auto_awesome, size: 24, color: gold),
          line([gold, clear]),
        ],
      ),
    );
  }
}

/// Fades and lifts [child] into place once, when it is first shown.
class _Entrance extends StatelessWidget {
  const _Entrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Android and iOS report the reduced motion setting separately.
    final still =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.reduceMotionOf(context);
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: still ? Duration.zero : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, shown, child) => Opacity(
        opacity: shown,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - shown)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _MessageText extends StatelessWidget {
  const _MessageText(this.message);

  final Message message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      spacing: 16,
      children: [
        Semantics(
          header: true,
          child: Text(
            message.title,
            style: theme.textTheme.headlineMedium,
            textAlign: .center,
          ),
        ),
        Text(
          message.body,
          style: theme.textTheme.titleLarge,
          textAlign: .center,
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 24,
    children: [
      Text(
        text,
        style: Theme.of(context).textTheme.titleLarge,
        textAlign: .center,
      ),
      FilledButton(onPressed: onRetry, child: const Text('Try again')),
    ],
  );
}
