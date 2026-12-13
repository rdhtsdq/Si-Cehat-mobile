import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Official Si Cehat brand icon sourced from the web app (`/icons/app-icon-512x512.png`).
class AppBrandIcon extends StatelessWidget {
  static const String assetPath = 'assets/icons/app_icon.png';

  final double size;
  final double? borderRadius;
  final bool showShadow;
  final String semanticLabel;

  const AppBrandIcon({
    super.key,
    this.size = 72,
    this.borderRadius,
    this.showShadow = true,
    this.semanticLabel = 'Logo Si Cehat',
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.24);

    return Semantics(
      image: true,
      label: semanticLabel,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFFFEF8E7),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: showShadow
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    blurRadius: size * 0.2,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Transform.scale(
            scale: 1.05,
            child: Image.asset(
              assetPath,
              width: size,
              height: size,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.veryLightGreen,
                child: Icon(
                  Icons.favorite_rounded,
                  size: size * 0.48,
                  color: AppColors.primaryGreenDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
