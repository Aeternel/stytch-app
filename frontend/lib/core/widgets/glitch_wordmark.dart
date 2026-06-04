import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/stytch_colors.dart';

class GlitchWordmark extends StatefulWidget {
  const GlitchWordmark({
    super.key,
    this.size = 40,
    this.accent = StytchColors.gold,
  });

  final double size;
  final Color accent;

  @override
  State<GlitchWordmark> createState() => _GlitchWordmarkState();
}

class _GlitchWordmarkState extends State<GlitchWordmark> {
  late final Timer _timer;
  double _offset = 0;
  bool _burst = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1200), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        final nextGlitch = _offset == 0;
        _offset = nextGlitch ? 2 : 0;
        _burst = nextGlitch;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.displayMedium?.copyWith(
      fontSize: widget.size,
      fontWeight: FontWeight.w700,
      letterSpacing: -2,
      color: StytchColors.textBright,
    );

    return Stack(
      children: [
        if (_burst)
          Transform.translate(
            offset: Offset(_offset * 1.8, -0.6),
            child: Text(
              'STYTCH',
              style: style?.copyWith(
                color: const Color(0xFFFF2D55).withValues(alpha: 0.65),
              ),
            ),
          ),
        if (_burst)
          Transform.translate(
            offset: Offset(-_offset * 1.4, 0.8),
            child: Text(
              'STYTCH',
              style: style?.copyWith(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.65),
              ),
            ),
          ),
        if (_burst)
          Transform.translate(
            offset: Offset(0, _offset * 0.45),
            child: Text(
              'STYTCH',
              style: style?.copyWith(
                color: const Color(0xFFFFFF4D).withValues(alpha: 0.6),
              ),
            ),
          ),
        Transform.translate(
          offset: Offset(_offset, 0),
          child: Text('STYTCH', style: style?.copyWith(color: widget.accent)),
        ),
        Transform.translate(
          offset: Offset(-_offset, 0),
          child: Text(
            'STYTCH',
            style: style?.copyWith(
              color: StytchColors.textBright.withValues(alpha: 0.14),
            ),
          ),
        ),
        Text('STYTCH', style: style?.copyWith(color: widget.accent)),
      ],
    );
  }
}
