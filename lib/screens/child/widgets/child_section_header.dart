import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/child_theme.dart';
import 'child_adventure_cards.dart';

/// Shared layered Warm Orange header for Child Mode tab screens.
///
/// Renders a curved orange backdrop with soft decorative circles behind
/// the header content and seamlessly overlaps the top of [overlapCard]
/// without fixed-height clipping even at 1.5x text scale.
class ChildLayeredHeader extends StatelessWidget {
  final String badgeText;
  final String title;
  final String? subtitle;
  final String illustrationAsset;
  final String fallbackEmoji;
  final Color illustrationBg;
  final Widget? topTrailing;
  final Widget? overlapCard;
  final double backdropBottomInset;

  const ChildLayeredHeader({
    super.key,
    required this.badgeText,
    required this.title,
    this.subtitle,
    required this.illustrationAsset,
    required this.fallbackEmoji,
    this.illustrationBg = ChildColors.softOrange,
    this.topTrailing,
    this.overlapCard,
    this.backdropBottomInset = 56,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final hasOverlap = overlapCard != null;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: hasOverlap ? backdropBottomInset : 0,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(32),
            ),
            child: Container(
              color: ChildColors.primary,
              child: Stack(
                children: [
                  Positioned(
                    top: -36,
                    right: -24,
                    child: Container(
                      width: 164,
                      height: 164,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ChildColors.tangerine.withValues(alpha: 0.28),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -28,
                    left: -24,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ChildColors.honey.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                topInset + AppSpacing.sm,
                AppSpacing.pageGutter,
                hasOverlap ? AppSpacing.md : AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color:
                                ChildColors.onPrimary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badgeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ChildTypography.caption.copyWith(
                              color: ChildColors.headerSubtitle,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (topTrailing != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        topTrailing!,
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: ChildTypography.heroTitle.copyWith(
                                color: ChildColors.onPrimary,
                              ),
                            ),
                            if (subtitle != null &&
                                subtitle!.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                subtitle!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: ChildTypography.caption.copyWith(
                                  color: ChildColors.headerSubtitle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: ChildColors.honey,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: ChildIllustrationBox(
                          assetPath: illustrationAsset,
                          fallbackEmoji: fallbackEmoji,
                          bg: illustrationBg,
                          width: 78,
                          height: 78,
                          radius: 21,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (overlapCard != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageGutter,
                ),
                child: overlapCard!,
              ),
          ],
        ),
      ],
    );
  }
}
