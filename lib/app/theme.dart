import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../features/messages/domain/message_theme.dart';

/// The bundled serif used for titles. Other text keeps the system font.
const titleFontFamily = 'Cormorant Garamond';

/// Violet for controls and gold as the secondary accent.
final _lightColors =
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF4B3A9B),
      brightness: .light,
    ).copyWith(
      primary: const Color(0xFF4B3A9B),
      onPrimary: const Color(0xFFFFFFFF),
      secondary: const Color(0xFF7A5600),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFFE4DDFA),
      onSecondaryContainer: const Color(0xFF35277A),
      surface: const Color(0xFFFBF8FF),
      onSurface: const Color(0xFF1F1A3D),
      onSurfaceVariant: const Color(0xFF4A4466),
      surfaceContainerLow: const Color(0xFFFFFBFF),
      outlineVariant: const Color(0xFFCFC6E6),
    );

final _darkColors =
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF4B3A9B),
      brightness: .dark,
    ).copyWith(
      primary: const Color(0xFFCBBEFF),
      onPrimary: const Color(0xFF2A1B6B),
      secondary: const Color(0xFFEBCB82),
      onSecondary: const Color(0xFF3D2E00),
      secondaryContainer: const Color(0xFF3D3878),
      onSecondaryContainer: const Color(0xFFE6DEFF),
      surface: const Color(0xFF12143A),
      onSurface: const Color(0xFFF0ECFF),
      onSurfaceVariant: const Color(0xFFCDC6E6),
      surfaceContainerLow: const Color(0xFF1E1F52),
      outlineVariant: const Color(0xFF4C4880),
    );

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == .dark;
  final colors = dark ? _darkColors : _lightColors;
  final text = _textTheme(ThemeData(colorScheme: colors).textTheme);
  const buttonShape = StadiumBorder();
  const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 12);

  return ThemeData(
    colorScheme: colors,
    textTheme: text,
    extensions: [
      dark ? SkyColors.night : SkyColors.dawn,
      dark ? MessageThemeColors.dark : MessageThemeColors.light,
    ],
    // SkyBackground paints behind the message screens.
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: AppBarThemeData(
      backgroundColor: Colors.transparent,
      foregroundColor: colors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: text.headlineSmall,
      // A transparent bar gives Flutter no color to derive this from.
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: brightness,
        statusBarIconBrightness: dark ? .light : .dark,
        // Android otherwise styles its navigation bar for the device theme,
        // which may differ from the app's. Newer versions ignore the color and
        // show the app behind the bar.
        systemNavigationBarColor: colors.surface,
        systemNavigationBarIconBrightness: dark ? .light : .dark,
        systemNavigationBarContrastEnforced: false,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: buttonShape, padding: buttonPadding),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: buttonShape),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: colors.secondary,
      subtitleTextStyle: text.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant,
      ),
    ),
  );
}

TextTheme _textTheme(TextTheme base) {
  // Cormorant Garamond has small letters, so titles are larger and bolder than
  // the Material defaults.
  TextStyle? title(TextStyle? style, double size) => style?.copyWith(
    fontFamily: titleFontFamily,
    fontSize: size,
    fontWeight: .w600,
    fontVariations: const [FontVariation.weight(600)],
    height: 1.15,
    letterSpacing: 0,
  );
  return base.copyWith(
    headlineMedium: title(base.headlineMedium, 38),
    headlineSmall: title(base.headlineSmall, 28),
    titleLarge: base.titleLarge?.copyWith(fontSize: 20, height: 1.65),
  );
}

/// The colors of the sky behind the message screens.
@immutable
class SkyColors extends ThemeExtension<SkyColors> {
  const SkyColors({
    required this.top,
    required this.middle,
    required this.bottom,
    required this.star,
  });

  static const night = SkyColors(
    top: Color(0xFF0A0D2C),
    middle: Color(0xFF1A1A4A),
    bottom: Color(0xFF38275F),
    star: Color(0xFFF6E7BE),
  );

  /// Stars have faded by dawn.
  static const dawn = SkyColors(
    top: Color(0xFFE3DFF8),
    middle: Color(0xFFF6E8F1),
    bottom: Color(0xFFFFF2DB),
    star: Color(0x00FFFFFF),
  );

  final Color top;
  final Color middle;
  final Color bottom;
  final Color star;

  List<Color> get gradient => [top, middle, bottom];

  @override
  SkyColors copyWith({Color? top, Color? middle, Color? bottom, Color? star}) =>
      SkyColors(
        top: top ?? this.top,
        middle: middle ?? this.middle,
        bottom: bottom ?? this.bottom,
        star: star ?? this.star,
      );

  @override
  SkyColors lerp(SkyColors? other, double t) => other == null
      ? this
      : SkyColors(
          top: Color.lerp(top, other.top, t)!,
          middle: Color.lerp(middle, other.middle, t)!,
          bottom: Color.lerp(bottom, other.bottom, t)!,
          star: Color.lerp(star, other.star, t)!,
        );
}

/// The color of each message theme, for the border, picture and name on a card.
@immutable
class MessageThemeColors extends ThemeExtension<MessageThemeColors> {
  const MessageThemeColors(this._colors);

  static const light = MessageThemeColors({
    .trust: Color(0xFF5B3FA8),
    .guidance: Color(0xFF7A5600),
    .sky: Color(0xFF2F4F9E),
    .nature: Color(0xFF2F6B3A),
    .rest: Color(0xFF4A6480),
    .courage: Color(0xFFB3261E),
    .healing: Color(0xFF00696B),
    .selfWorth: Color(0xFF8A2F86),
    .connection: Color(0xFFA8326E),
    .joy: Color(0xFF97500A),
  });

  static const dark = MessageThemeColors({
    .trust: Color(0xFFCBBEFF),
    .guidance: Color(0xFFEBCB82),
    .sky: Color(0xFF9CC2FF),
    .nature: Color(0xFFA3D9A0),
    .rest: Color(0xFFB8C9DC),
    .courage: Color(0xFFFFB0A3),
    .healing: Color(0xFF86D6D3),
    .selfWorth: Color(0xFFEEB1EE),
    .connection: Color(0xFFFFAFCB),
    .joy: Color(0xFFFFC08A),
  });

  final Map<MessageTheme, Color> _colors;

  Color of(MessageTheme theme) => _colors[theme]!;

  @override
  MessageThemeColors copyWith() => this;

  @override
  MessageThemeColors lerp(MessageThemeColors? other, double t) => other == null
      ? this
      : MessageThemeColors({
          for (final theme in MessageTheme.values)
            theme: Color.lerp(of(theme), other.of(theme), t)!,
        });
}
