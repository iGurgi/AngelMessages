import 'dart:convert';
import 'dart:io';

import 'package:angel_messages/app/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

String _hex(Color color) =>
    color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();

void main() {
  test('the App Store icon is 1024px with no transparency', () {
    final png = File(
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png',
    ).readAsBytesSync().buffer.asByteData();
    expect(png.getUint32(16), 1024);
    expect(png.getUint32(20), 1024);
    expect(png.getUint8(25), 2, reason: 'color type 2 is RGB without alpha');
  });

  test('the Android notification icon has the shapes of the app icon', () {
    List<String?> shapes(String name) => [
      for (final match in RegExp('android:pathData="([^"]+)"').allMatches(
        File('android/app/src/main/res/drawable/$name.xml').readAsStringSync(),
      ))
        match.group(1),
    ];
    final appIcon = shapes('ic_launcher_foreground');
    expect(appIcon, isNotEmpty);
    expect(shapes('ic_notification'), appIcon);
  });

  test('the Android icon background uses the night sky colors', () {
    final background = File(
      'android/app/src/main/res/drawable/ic_launcher_background.xml',
    ).readAsStringSync();
    const sky = SkyColors.night;
    for (final (name, color) in [
      ('startColor', sky.top),
      ('centerColor', sky.middle),
      ('endColor', sky.bottom),
    ]) {
      expect(background, contains('android:$name="#${_hex(color)}"'));
    }
  });

  test('launch screens use the theme colors', () {
    final iosFile = File(
      'ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json',
    );
    final ios = jsonDecode(iosFile.readAsStringSync()) as Map<String, dynamic>;
    final iosColors = (ios['colors'] as List).cast<Map<String, dynamic>>();
    for (final (brightness, folder) in [
      (Brightness.light, 'values'),
      (Brightness.dark, 'values-night'),
    ]) {
      final theme = buildTheme(brightness);
      final sky = theme.extension<SkyColors>()!;
      final android = File('android/app/src/main/res/$folder/colors.xml')
          .readAsStringSync();
      for (final (name, color) in [
        ('launch_sky_top', sky.top),
        ('launch_sky_middle', sky.middle),
        ('launch_sky_bottom', sky.bottom),
        ('launch_symbol', theme.colorScheme.secondary),
      ]) {
        expect(android, contains('name="$name">#${_hex(color)}<'));
      }
      // The light color is the entry with no appearance.
      final iosColor = iosColors.singleWhere((entry) {
        final appearances = entry['appearances'] as List? ?? const [];
        final isDark = appearances.any(
          (appearance) => (appearance as Map)['value'] == 'dark',
        );
        return isDark == (brightness == Brightness.dark);
      });
      final middle = _hex(sky.middle);
      expect((iosColor['color'] as Map)['components'], {
        'alpha': '1.000',
        'red': '0x${middle.substring(2, 4)}',
        'green': '0x${middle.substring(4, 6)}',
        'blue': '0x${middle.substring(6, 8)}',
      });
    }
  });

  test('widgets use the theme colors', () {
    final swift = File('ios/MessageWidget/MessageWidget.swift')
        .readAsStringSync();
    for (final (brightness, folder) in [
      (Brightness.light, 'values'),
      (Brightness.dark, 'values-night'),
    ]) {
      final theme = buildTheme(brightness);
      final colors = theme.colorScheme;
      final android = File('android/app/src/main/res/$folder/colors.xml')
          .readAsStringSync();
      for (final (name, color) in [
        ('widget_background', colors.surface),
        ('widget_title', colors.onSurface),
        ('widget_body', colors.onSurfaceVariant),
      ]) {
        expect(android, contains('name="$name">#${_hex(color)}<'));
      }
      for (final color in [
        ...theme.extension<SkyColors>()!.gradient,
        colors.onSurface,
        colors.onSurfaceVariant,
      ]) {
        expect(swift, contains('0x${_hex(color).substring(2)}'));
      }
    }
  });
}
