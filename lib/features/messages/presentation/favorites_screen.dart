import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/sky_background.dart';
import '../../../app/theme.dart';
import '../application/favorites.dart';
import '../domain/favorite.dart';
import 'favorite_button.dart';
import 'message_theme_style.dart';
import 'message_view.dart';

/// The messages the user saved, newest first.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SkyBackground(
    child: Scaffold(
      appBar: AppBar(
        // Shrinks large text to fit beside the back button on a small phone.
        title: const FittedBox(fit: .scaleDown, child: Text('Favorites')),
      ),
      body: SafeArea(
        child: switch (ref.watch(favoritesProvider)) {
          AsyncValue(value: []) => const _Notice(
            title: 'No favorites yet',
            text: 'Tap the heart below a message to save it here.',
          ),
          AsyncValue(value: final favorites?) => ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: favorites.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) => _FavoriteCard(
              key: ValueKey(favorites[index].message.id),
              favorites[index],
            ),
          ),
          AsyncValue(hasError: true) => _Notice(
            title: 'Your favorites could not be loaded.',
            onRetry: () => ref.invalidate(favoritesProvider),
          ),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    ),
  );
}

class _FavoriteCard extends ConsumerWidget {
  const _FavoriteCard(this.favorite, {super.key});

  final Favorite favorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final message = favorite.message;
    final messageTheme = message.theme;
    final largeText = hasLargeText(context);
    final removeButton = IconButton(
      icon: const Icon(Icons.favorite),
      color: theme.colorScheme.primary,
      tooltip: 'Remove from favorites',
      onPressed: () => _remove(context, ref),
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: .antiAlias,
      // Keeps the button apart from the message for screen readers.
      semanticContainer: false,
      child: Column(
        crossAxisAlignment: .end,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            // Large text needs the width.
            leading: largeText
                ? null
                : Icon(
                    messageTheme?.icon ?? Icons.auto_awesome,
                    color: messageTheme == null
                        ? null
                        : theme.extension<MessageThemeColors>()!.of(
                            messageTheme,
                          ),
                  ),
            title: Text(
              message.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                // Keeps long words whole on a small phone.
                fontSize: largeText ? 20 : 24,
              ),
            ),
            subtitle: Text(message.body, maxLines: 2, overflow: .ellipsis),
            trailing: largeText ? null : removeButton,
            onTap: () =>
                context.go('/favorites/${Uri.encodeComponent(message.id)}'),
          ),
          if (largeText) removeButton,
        ],
      ),
    );
  }

  void _remove(BuildContext context, WidgetRef ref) {
    // Undo has to work after this card, or the whole screen, is gone.
    final messenger = ScaffoldMessenger.of(context);
    final favorites = ref.read(favoritesProvider.notifier);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Removed from favorites'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => unawaited(
              reportFavoriteFailure(messenger, favorites.restore(favorite)),
            ),
          ),
        ),
      );
    unawaited(
      reportFavoriteFailure(messenger, favorites.remove(favorite.message.id)),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.title, this.text, this.onRetry});

  final String title;
  final String? text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 16,
          children: [
            Icon(
              Icons.favorite_border,
              size: 48,
              color: theme.colorScheme.secondary,
            ),
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                // Keeps long words whole on a small phone.
                fontSize: hasLargeText(context) ? 20 : null,
              ),
              textAlign: .center,
            ),
            if (text case final text?)
              Text(text, style: theme.textTheme.titleLarge, textAlign: .center),
            if (onRetry != null)
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
