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

class _BackgroundGrid extends StatefulWidget {
  const _BackgroundGrid();

  @override
  State<_BackgroundGrid> createState() => _BackgroundGridState();
}

class _BackgroundGridState extends State<_BackgroundGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          CustomPaint(painter: _GridPainter(_controller.value)),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.time);

  final double time;

  static const _step = 28.0;
  static const _amplitude = 2.2;
  static const _wavelength = 240.0;
  static const _sample = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = StytchColors.borderDark.withValues(alpha: 0.55);

    final phase = time * 2 * math.pi;

    var row = 0;
    for (double dy = 0; dy < size.height; dy += _step) {
      final rowPhase = phase + row * 0.45;
      final weight = dy / size.height;
      final path = Path();
      for (double dx = 0; dx <= size.width; dx += _sample) {
        final y =
            dy +
            _amplitude *
                weight *
                math.sin((dx / _wavelength) * 2 * math.pi + rowPhase);
        if (dx == 0) {
          path.moveTo(dx, y);
        } else {
          path.lineTo(dx, y);
        }
      }
      canvas.drawPath(path, paint);
      row++;
    }

    var col = 0;
    for (double dx = 0; dx < size.width; dx += _step) {
      final colPhase = phase + col * 0.45;
      final path = Path();
      for (double dy = 0; dy <= size.height; dy += _sample) {
        final weight = dy / size.height;
        final x =
            dx +
            _amplitude *
                weight *
                math.sin((dy / _wavelength) * 2 * math.pi + colPhase);
        if (dy == 0) {
          path.moveTo(x, dy);
        } else {
          path.lineTo(x, dy);
        }
      }
      canvas.drawPath(path, paint);
      col++;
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
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.time != time;
}
