import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/notifications/application/app_refresher.dart';
import '../features/notifications/application/notification_providers.dart';
import '../features/notifications/domain/theme_choice.dart';
import '../features/plus/application/plus_purchases.dart';
import 'router.dart';
import 'theme.dart';

class AngelMessagesApp extends ConsumerStatefulWidget {
  const AngelMessagesApp({super.key, this.startupTheme = .system});

  /// Used until the settings have loaded, so the first frame has the right
  /// theme.
  final ThemeChoice startupTheme;

  @override
  ConsumerState<AngelMessagesApp> createState() => _AngelMessagesAppState();
}

class _AngelMessagesAppState extends ConsumerState<AngelMessagesApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onAppOpened);
    _onAppOpened();
  }

  void _onAppOpened() {
    unawaited(ref.read(appRefresherProvider.notifier).onAppOpened());
    unawaited(ref.read(plusPurchasesProvider.notifier).check());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(settingsProvider.select((s) => s.value?.theme));
    return MaterialApp.router(
      title: 'Angel Messages',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (saved ?? widget.startupTheme) {
        .system => ThemeMode.system,
        .light => ThemeMode.light,
        .dark => ThemeMode.dark,
      },
      routerConfig: ref.watch(routerProvider),
    );
  }
}
