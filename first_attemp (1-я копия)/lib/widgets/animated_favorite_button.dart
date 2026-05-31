import 'package:flutter/material.dart';
import '../utils/custom_curve.dart';

class AnimatedFavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;

  const AnimatedFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isFavorite ? 1.0 : 0.7,
      duration: const Duration(milliseconds: 300),
      curve: const CubicCurve(),
      onEnd: () {
        if (isFavorite) {
          debugPrint('Favorite animation completed - item is now favorited');
        }
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
          begin: isFavorite ? 0.8 : 1.0,
          end: isFavorite ? 1.0 : 0.8,
        ),
        duration: const Duration(milliseconds: 300),
        curve: const CubicCurve(),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: onTap,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                splashRadius: 18,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.grey,
                  size: 18,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


