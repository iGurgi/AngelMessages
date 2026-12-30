import 'package:material_ui/material_ui.dart';

import '../domain/message_theme.dart';

/// How each theme is named and pictured. Its color is in `MessageThemeColors`.
extension MessageThemeStyle on MessageTheme {
  String get label => switch (this) {
    .trust => 'Trust & timing',
    .guidance => 'Angels & guidance',
    .sky => 'Moon & stars',
    .nature => 'Nature & seasons',
    .rest => 'Rest & gentleness',
    .courage => 'Courage & beginnings',
    .healing => 'Healing & letting go',
    .selfWorth => 'Self-worth',
    .connection => 'Love & connection',
    .joy => 'Joy & gratitude',
  };

  IconData get icon => switch (this) {
    .trust => Icons.hourglass_bottom,
    .guidance => Icons.flare,
    .sky => Icons.nightlight_round,
    .nature => Icons.eco,
    .rest => Icons.spa,
    .courage => Icons.wb_twilight,
    .healing => Icons.water_drop,
    .selfWorth => Icons.diamond,
    .connection => Icons.favorite,
    .joy => Icons.auto_fix_high,
  };
}
