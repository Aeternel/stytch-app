import 'package:flutter/material.dart';

import '../theme/stytch_colors.dart';

class EdgePanel extends StatelessWidget {
  const EdgePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.accent = StytchColors.borderLight,
    this.backgroundColor = StytchColors.panel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color accent;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _CutCornerClipper(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [backgroundColor, backgroundColor],
          ),
          border: Border.all(color: accent, width: 1),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _CutCornerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const cut = 18.0;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, size.height)
      ..lineTo(cut, size.height)
      ..lineTo(0, size.height - cut)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
