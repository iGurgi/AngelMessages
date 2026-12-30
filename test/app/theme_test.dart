import 'dart:math';

import 'package:angel_messages/app/app.dart';
import 'package:angel_messages/app/font_license.dart';
import 'package:angel_messages/app/router.dart';
import 'package:angel_messages/app/theme.dart';
import 'package:angel_messages/features/messages/application/message_providers.dart';
import 'package:angel_messages/features/messages/domain/message_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    group('${brightness.name} mode', () {
      test('text has enough contrast', () {
        final theme = buildTheme(brightness);
        final colors = theme.colorScheme;
        final [top, middle, bottom] = theme.extension<SkyColors>()!.gradient;
        final sky = [
          for (var t = 0.0; t <= 1; t += 0.1) ...[
            Color.lerp(top, middle, t)!,
            Color.lerp(middle, bottom, t)!,
          ],
        ];
        final surfaces = [
          ...sky,
          theme.cardTheme.color!,
          colors.surfaceContainerHigh, // Dialogs.
        ];
        for (final text in [
          colors.onSurface,
          colors.onSurfaceVariant,
          colors.primary,
          colors.secondary,
        ]) {
          for (final surface in surfaces) {
            expect(
              _contrast(text, surface),
              greaterThanOrEqualTo(4.5),
              reason: '$text on $surface',
            );
          }
        }
        final accents = theme.extension<MessageThemeColors>()!;
        for (final messageTheme in MessageTheme.values) {
          expect(
            _contrast(accents.of(messageTheme), theme.cardTheme.color!),
            greaterThanOrEqualTo(4.5),
            reason: messageTheme.name,
          );
        }
        expect(
          _contrast(colors.onPrimary, colors.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.onSecondaryContainer, colors.secondaryContainer),
          greaterThanOrEqualTo(4.5),
        );
      });

      testWidgets('every screen uses the theme and is readable', (
        tester,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final app = TestApp(gateway: FakeNotificationGateway(enabled: false));
        addTearDown(app.close);
        final messages = app.container.read(messageRepositoryProvider);
        await messages.saveMessages([testMessage('a')]);
        await messages.open('a');
        await messages.saveFavorite('a', app.now);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: app.container,
            child: const AngelMessagesApp(),
          ),
        );
        for (final (location, title) in [
          (todayLocation, 'Angel Messages'),
          (locationForMessage('a'), 'Message'),
          (favoritesLocation, 'Favorites'),
          (settingsLocation, 'Settings'),
        ]) {
          app.container.read(routerProvider).go(location);
          await tester.pumpAndSettle();
          final theme = Theme.of(tester.element(find.text(title)));
          expect(theme.brightness, brightness);
          expect(theme.extension<SkyColors>(), isNotNull);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        await tester.pumpWidget(const SizedBox());
        app.container.dispose();
        await tester.pump();
      });
    });
  }

  testWidgets('the title font and its license are bundled', (tester) async {
    final manifest = await rootBundle.loadString('FontManifest.json');
    expect(manifest, contains(titleFontFamily));
    final font = await rootBundle.load('assets/fonts/CormorantGaramond.ttf');
    expect(font.lengthInBytes, greaterThan(0));

    registerFontLicense();
    final entries = await tester.runAsync(LicenseRegistry.licenses.toList);
    final entry = entries!.singleWhere(
      (entry) => entry.packages.contains(titleFontFamily),
    );
    expect(
      entry.paragraphs.map((p) => p.text).join(' '),
      contains('SIL OPEN FONT LICENSE'),
    );
  });
}
