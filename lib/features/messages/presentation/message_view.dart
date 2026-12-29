import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/message.dart';

/// Shows a message in full, or its loading and error states.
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
      AsyncValue(value: final message?) => _MessageText(message),
      AsyncValue(hasError: true) => _Notice(
        text: 'Your message could not be loaded.',
        onRetry: onRetry,
      ),
      AsyncValue(isLoading: true) => const CircularProgressIndicator.adaptive(),
      _ => _Notice(text: 'There are no messages yet.', onRetry: onRetry),
    };
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth - 48,
              minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: .center,
              spacing: 32,
              children: [content, ?footer],
            ),
          ),
        ),
      ),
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
        ExcludeSemantics(
          child: Icon(
            Icons.auto_awesome,
            size: 40,
            color: theme.colorScheme.secondary,
          ),
        ),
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
    spacing: 16,
    children: [
      Text(text, textAlign: .center),
      FilledButton(onPressed: onRetry, child: const Text('Try again')),
    ],
  );
}
