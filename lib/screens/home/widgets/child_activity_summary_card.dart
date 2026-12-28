import 'package:flutter/material.dart';
import '../../../core/constants/child_assets.dart';
import '../../../core/constants/typography.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/child_theme.dart';
import '../../../core/widgets/calm_widgets.dart';
import '../../child/widgets/child_adventure_cards.dart';

class ChildActivitySummaryCard extends StatelessWidget {
  final String childName;
  final int childActivityCount;
  final int waterGlasses;
  final VoidCallback onOpenChildMode;
  final VoidCallback onOpenTracker;

  const ChildActivitySummaryCard({
    super.key,
    required this.childName,
    required this.childActivityCount,
    required this.waterGlasses,
    required this.onOpenChildMode,
    required this.onOpenTracker,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: ChildColors.honey,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const ChildIllustrationBox(
                  assetPath: ChildAssets.heroKid,
                  fallbackEmoji: '🧒',
                  bg: ChildColors.softOrange,
                  width: 46,
                  height: 46,
                  radius: 14,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aktivitas Mode Anak ($childName)',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$childActivityCount kegiatan dicatat anak · $waterGlasses/8 gelas air hari ini',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onOpenTracker,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.minTouchTarget + 2),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Lihat Riwayat',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: FilledButton(
                  onPressed: onOpenChildMode,
                  style: FilledButton.styleFrom(
                    backgroundColor: ChildColors.primary,
                    foregroundColor: ChildColors.onPrimary,
                    minimumSize: const Size(0, AppSizes.minTouchTarget + 2),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Buka Mode Anak',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
