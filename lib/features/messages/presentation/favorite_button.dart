import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/favorites.dart';
import '../domain/message.dart';

/// Saves the message on screen as a favorite, or removes it. Takes no space
/// until [message] has loaded.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.message});

  final AsyncValue<Message?> message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The same condition as MessageView, so this saves what it shows.
    final message = this.message.value;
    if (message == null) return const SizedBox.shrink();
    // Null until the favorites have loaded.
    final saved = ref.watch(
      favoritesProvider.select(
        (favorites) => favorites.value?.any((f) => f.message.id == message.id),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        value: switch (saved) {
          true => 'Saved',
          false => 'Not saved',
          null => null,
        },
        child: IconButton(
          iconSize: 32,
          color: Theme.of(context).colorScheme.primary,
          isSelected: saved ?? false,
          icon: const Icon(Icons.favorite_border),
          selectedIcon: const Icon(Icons.favorite),
          tooltip: saved ?? false
              ? 'Remove from favorites'
              : 'Save to favorites',
          onPressed: saved == null
              ? null
              : () {
                  final favorites = ref.read(favoritesProvider.notifier);
                  unawaited(
                    reportFavoriteFailure(
                      ScaffoldMessenger.of(context),
                      saved
                          ? favorites.remove(message.id)
                          : favorites.save(message),
                    ),
                  );
                },
        ),
      ),
    );
  }
}

/// Waits for [change] and tells the user if it could not be stored.
Future<void> reportFavoriteFailure(
  ScaffoldMessengerState messenger,
  Future<void> change,
) async {
  try {
    await change;
  } catch (error, stackTrace) {
    developer.log(
      'Could not change a favorite',
      name: 'favorites',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Your favorites could not be changed. Please try again.',
          ),
        ),
      );
  }
}
