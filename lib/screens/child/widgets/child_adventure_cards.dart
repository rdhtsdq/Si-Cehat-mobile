import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/child_theme.dart';

/// Renders a Child Mode storybook illustration with a safe fallback glyph.
class ChildIllustrationBox extends StatelessWidget {
  final String assetPath;
  final String fallbackEmoji;
  final Color bg;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  const ChildIllustrationBox({
    super.key,
    required this.assetPath,
    required this.fallbackEmoji,
    required this.bg,
    this.width,
    this.height,
    this.radius = 18,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: bg,
        alignment: Alignment.center,
        child: Image.asset(
          assetPath,
          width: width,
          height: height,
          fit: fit,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => Text(
            fallbackEmoji,
            style: const TextStyle(fontSize: 32),
          ),
        ),
      ),
    );
  }
}

/// Full-width featured adventure spotlight card on the Child Mode dashboard.
class ChildFeaturedAdventureCard extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String assetPath;
  final String fallbackEmoji;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  const ChildFeaturedAdventureCard({
    super.key,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.assetPath,
    required this.fallbackEmoji,
    required this.bg,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
              border: Border.all(
                color: accent.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        title,
                        style: ChildTypography.sectionTitle.copyWith(
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: ChildTypography.caption.copyWith(
                          color: ChildColors.ink.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: ChildColors.paper,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                ctaLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: accent,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ChildIllustrationBox(
                  assetPath: assetPath,
                  fallbackEmoji: fallbackEmoji,
                  bg: bg,
                  width: 108,
                  height: 108,
                  radius: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Playful bento grid tile for secondary Child Mode adventures.
class ChildAdventureGridCard extends StatelessWidget {
  final String title;
  final String badge;
  final String subtitle;
  final String assetPath;
  final String fallbackEmoji;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  const ChildAdventureGridCard({
    super.key,
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.assetPath,
    required this.fallbackEmoji,
    required this.bg,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $badge. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
              border: Border.all(color: ChildColors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChildIllustrationBox(
                  assetPath: assetPath,
                  fallbackEmoji: fallbackEmoji,
                  bg: bg,
                  height: 102,
                  radius: 16,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: ChildTypography.cardTitle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: ChildTypography.caption,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
