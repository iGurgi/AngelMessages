import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Paints the sky from the theme behind [child]: stars at night, a plain
/// gradient at dawn. Android's navigation bar continues the bottom of the sky.
class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sky = theme.extension<SkyColors>()!;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.appBarTheme.systemOverlayStyle!.copyWith(
        systemNavigationBarColor: sky.bottom,
      ),
      child: CustomPaint(painter: _SkyPainter(sky), child: child),
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.colors);

  final SkyColors colors;

  /// Positions as a fraction of the screen, the same on every screen so the
  /// sky stays still while navigating.
  static final List<({Offset at, double radius, double opacity})> _stars = () {
    final random = Random(11);
    return [
      for (var i = 0; i < 90; i++)
        (
          at: Offset(random.nextDouble(), random.nextDouble()),
          radius: 0.4 + random.nextDouble() * 0.8,
          opacity: 0.25 + random.nextDouble() * 0.55,
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          colors: colors.gradient,
        ).createShader(area),
    );
    if (colors.star.a == 0) return;
    for (final star in _stars) {
      canvas.drawCircle(
        star.at.scale(size.width, size.height),
        star.radius,
        Paint()
          ..color = colors.star.withValues(alpha: colors.star.a * star.opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => oldDelegate.colors != colors;
}
