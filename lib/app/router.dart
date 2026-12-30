import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/messages/application/message_providers.dart';
import '../features/messages/presentation/favorites_screen.dart';
import '../features/messages/presentation/message_screen.dart';
import '../features/messages/presentation/today_screen.dart';
import '../features/notifications/presentation/customize_screen.dart';
import '../features/notifications/presentation/settings_screen.dart';
import '../features/plus/presentation/plus_screen.dart';

part 'router.g.dart';

const todayLocation = '/';
const favoritesLocation = '/favorites';
const settingsLocation = '/settings';
const customizeLocation = '/settings/customize';
const plusLocation = '/plus';

/// The location for a tapped notification. Those without a message open Today.
String locationForMessage(String? id) =>
    id == null ? todayLocation : '/message/${Uri.encodeComponent(id)}';

String locationForFavorite(String id) =>
    '$favoritesLocation/${Uri.encodeComponent(id)}';

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: todayLocation,
        builder: (_, _) => const TodayScreen(),
        routes: [
          GoRoute(
            path: 'message/:id',
            redirect: (_, state) async {
              final id = state.pathParameters['id']!;
              final message = await ref
                  .read(messageRepositoryProvider)
                  .find(id);
              return message == null ? todayLocation : null;
            },
            builder: (_, state) =>
                MessageScreen(messageId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'favorites',
            builder: (_, _) => const FavoritesScreen(),
            routes: [
              GoRoute(
                path: ':id',
                redirect: (_, state) async {
                  final message = await ref
                      .read(messageRepositoryProvider)
                      .find(state.pathParameters['id']!);
                  return message == null ? favoritesLocation : null;
                },
                builder: (_, state) =>
                    MessageScreen.favorite(state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'settings',
            builder: (_, _) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'customize',
                builder: (_, _) => const CustomizeScreen(),
              ),
            ],
          ),
          GoRoute(path: 'plus', builder: (_, _) => const PlusScreen()),
        ],
      ),
    ],
    onException: (_, _, router) => router.go(todayLocation),
  );
  ref.onDispose(router.dispose);
  return router;
}
