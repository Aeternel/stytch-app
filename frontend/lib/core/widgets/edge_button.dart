import 'package:flutter/material.dart';

import '../theme/stytch_colors.dart';

class EdgeButton extends StatefulWidget {
  const EdgeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.accent = StytchColors.gold,
    this.isGhost = false,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color accent;
  final bool isGhost;
  final bool isLoading;
  final IconData? icon;

  @override
  State<EdgeButton> createState() => _EdgeButtonState();
}

class _EdgeButtonState extends State<EdgeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final fill = widget.isGhost
        ? StytchColors.panel
        : (enabled ? widget.accent : StytchColors.borderMid);
    final textColor = widget.isGhost
        ? StytchColors.textBright
        : StytchColors.black;
    final borderColor = enabled
        ? (widget.isGhost ? StytchColors.borderLight : widget.accent)
        : StytchColors.borderMid;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: borderColor, width: 1.4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.isLoading)
              SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: textColor,
                ),
              )
            else if (widget.icon != null)
              Icon(widget.icon, color: textColor, size: 18),
            if ((widget.icon != null || widget.isLoading) &&
                widget.label.isNotEmpty)
              const SizedBox(width: 10),
            if (widget.label.isNotEmpty)
              Text(
                widget.label.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: textColor,
                  letterSpacing: 1.3,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
