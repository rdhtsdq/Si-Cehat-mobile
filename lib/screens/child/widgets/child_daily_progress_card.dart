import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/child_theme.dart';

/// Compact daily progress summary card that overlaps the Child Mode header.
///
/// Surfaces XP, unlocked badge count, hydration progress with a quick "+1 Gelas"
/// action, and daily mission progress right on the dashboard.
class ChildDailyProgressCard extends StatelessWidget {
  final int xp;
  final int unlockedBadges;
  final int totalBadges;
  final int waterGlasses;
  final int waterTarget;
  final int completedMissions;
  final int totalMissions;
  final VoidCallback onAddWater;
  final VoidCallback? onOpenRewards;

  const ChildDailyProgressCard({
    super.key,
    required this.xp,
    required this.unlockedBadges,
    required this.totalBadges,
    required this.waterGlasses,
    this.waterTarget = 8,
    required this.completedMissions,
    required this.totalMissions,
    required this.onAddWater,
    this.onOpenRewards,
  });

  @override
  Widget build(BuildContext context) {
    final waterRatio = (waterGlasses / waterTarget).clamp(0.0, 1.0);
    final missionRatio = totalMissions == 0
        ? 0.0
        : (completedMissions / totalMissions).clamp(0.0, 1.0);
    final allMissionsDone =
        totalMissions > 0 && completedMissions >= totalMissions;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        border: Border.all(color: ChildColors.border, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1AC44D12),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top row: XP & Badges pills (tap opens Bintangku tab)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onOpenRewards,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _ProgressBadgePill(
                          emoji: '⭐',
                          label: '$xp Bintang XP',
                          bg: ChildColors.honey,
                          fg: ChildColors.ink,
                        ),
                        _ProgressBadgePill(
                          emoji: '🏅',
                          label: '$unlockedBadges/$totalBadges Lencana',
                          bg: ChildColors.softOrange,
                          fg: ChildColors.primaryDeep,
                        ),
                      ],
                    ),
                  ),
                  if (onOpenRewards != null)
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: ChildColors.primary,
                      size: 22,
                    ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: ChildColors.border),
          ),
          // Middle row: Hydration progress + quick "+1 Gelas" CTA
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ChildColors.skyBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('💧', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Minum Air',
                      style: ChildTypography.cardTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$waterGlasses/$waterTarget gelas hari ini',
                      style: ChildTypography.caption.copyWith(
                        color: ChildColors.skyWater,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: waterRatio,
                        minHeight: 7,
                        backgroundColor: ChildColors.skyBg,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          ChildColors.skyWater,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                button: true,
                label: 'Tambah 1 gelas air',
                child: FilledButton(
                  onPressed: onAddWater,
                  style: FilledButton.styleFrom(
                    backgroundColor: ChildColors.skyWater,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: const StadiumBorder(),
                    textStyle: ChildTypography.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: const Text('+1 Gelas'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Bottom row: Daily missions bar
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onOpenRewards,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: allMissionsDone
                    ? ChildColors.gardenBg
                    : ChildColors.cream,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: allMissionsDone
                      ? ChildColors.gardenGreen.withValues(alpha: 0.4)
                      : ChildColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Text('🎯', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Misi Hari Ini',
                          style: ChildTypography.caption.copyWith(
                            color: ChildColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        allMissionsDone
                            ? 'Semua selesai!'
                            : '$completedMissions/$totalMissions selesai',
                        style: ChildTypography.caption.copyWith(
                          color: allMissionsDone
                              ? ChildColors.gardenGreen
                              : ChildColors.primaryDeep,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: missionRatio,
                      minHeight: 7,
                      backgroundColor: ChildColors.softOrange2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        allMissionsDone
                            ? ChildColors.gardenGreen
                            : ChildColors.tangerine,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBadgePill extends StatelessWidget {
  final String emoji;
  final String label;
  final Color bg;
  final Color fg;

  const _ProgressBadgePill({
    required this.emoji,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
