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

  test('launch screens use the theme colors', () {
    final ios = File(
      'ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json',
    ).readAsStringSync();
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
      final middle = _hex(sky.middle);
      expect(
        ios.replaceAll(RegExp(r'\s'), ''),
        contains(
          '"red":"0x${middle.substring(2, 4)}",'
          '"green":"0x${middle.substring(4, 6)}",'
          '"blue":"0x${middle.substring(6, 8)}"',
        ),
      );
    }
  });
}
