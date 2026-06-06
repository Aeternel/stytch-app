import 'package:flutter/material.dart';

import '../theme/stytch_colors.dart';

class StitchGridTile extends StatelessWidget {
  const StitchGridTile({
    super.key,
    required this.imageUrl,
    required this.viewCount,
    this.onTap,
  });

  final String imageUrl;
  final int viewCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: StytchColors.panel,
          image: imageUrl.isNotEmpty
              ? DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: Stack(
          children: [
            if (imageUrl.isEmpty)
              const Center(
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: StytchColors.textFaint,
                ),
              ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: StytchColors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.visibility_outlined,
                      color: StytchColors.textBright,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _shortNumber(viewCount),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: StytchColors.textBright,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _shortNumber(int value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}M';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(1)}K';
  }
  return '$value';
}
