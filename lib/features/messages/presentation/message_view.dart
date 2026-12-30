import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../domain/message.dart';
import '../domain/message_theme.dart';
import 'message_theme_style.dart';

/// Shows a message in full on a card, or its loading, error and empty states.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.message,
    required this.onRetry,
    this.action,
    this.footer,
  });

  final AsyncValue<Message?> message;
  final VoidCallback onRetry;

  /// A button below the text of a loaded message.
  final Widget? action;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final content = switch (message) {
      AsyncValue(value: final message?) => _Entrance(
        // Refreshing the same message keeps the key, so it does not replay.
        key: ValueKey(message.id),
        child: Column(spacing: 16, children: [_MessageText(message), ?action]),
      ),
      AsyncValue(hasError: true) => _Notice(
        text: 'Your message could not be loaded.',
        onRetry: onRetry,
      ),
      AsyncValue(isLoading: true) => const CircularProgressIndicator.adaptive(),
      _ => _Notice(text: 'There are no messages yet.', onRetry: onRetry),
    };
    final margin = hasLargeText(context) ? 12.0 : 24.0;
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
                _MessageCard(theme: message.value?.theme, child: content),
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
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.5;

/// The softly glowing card behind the message, outlined in its theme's color.
class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.theme, required this.child});

  final MessageTheme? theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = theme == null ? null : _accentOf(context, theme);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 12,
      shadowColor: (accent ?? colors.primary).withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: .circular(28),
        side: accent == null
            ? BorderSide(color: colors.outlineVariant)
            : BorderSide(color: accent, width: 2),
      ),
      // Keeps the title a heading of its own for screen readers.
      semanticContainer: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: hasLargeText(context) ? 8 : 24,
          vertical: 40,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Column(spacing: 24, children: [_Ornament(theme), child]),
        ),
      ),
    );
  }
}

/// The picture and name of the message's theme between two fading lines, or a
/// small gold star if it has none.
class _Ornament extends StatelessWidget {
  const _Ornament(this.theme);

  final MessageTheme? theme;

  @override
  Widget build(BuildContext context) {
    final theme = this.theme;
    final color = _accentOf(context, theme);
    Widget line(List<Color> colors) => SizedBox(
      width: 40,
      height: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
      ),
    );
    final clear = color.withValues(alpha: 0);
    return Column(
      spacing: 12,
      children: [
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: .center,
            spacing: 12,
            children: [
              line([clear, color]),
              if (theme == null)
                Icon(Icons.auto_awesome, size: 24, color: color)
              else
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: .circle,
                    color: color.withValues(alpha: 0.14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Icon(theme.icon, size: 32, color: color),
                  ),
                ),
              line([color, clear]),
            ],
          ),
        ),
        if (theme != null)
          Text(
            theme.label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: color),
            textAlign: .center,
          ),
      ],
    );
  }
}

/// The color of [theme], or gold for a message without one.
Color _accentOf(BuildContext context, MessageTheme? theme) {
  final app = Theme.of(context);
  return theme == null
      ? app.colorScheme.secondary
      : app.extension<MessageThemeColors>()!.of(theme);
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
