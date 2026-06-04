import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/stytch_colors.dart';

class EdgeScaffold extends StatelessWidget {
  const EdgeScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StytchColors.scaffold,
      body: Stack(
        children: [
          const Positioned.fill(child: _BackgroundGrid()),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class _BackgroundGrid extends StatelessWidget {
  const _BackgroundGrid();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GridPainter());
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = StytchColors.borderDark.withValues(alpha: 0.55)
      ..strokeWidth = 1;

    const step = 28.0;
    for (double dx = 0; dx < size.width; dx += step) {
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
    }
    for (double dy = 0; dy < size.height; dy += step) {
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }

    final scanline = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          StytchColors.textBright.withValues(alpha: 0.02),
          Colors.transparent,
        ],
        transform: const GradientRotation(math.pi / 8),
      ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, scanline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
