import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../providers/app_providers.dart';
import '../education/playlab_game_screen.dart';
import 'move_active_screen.dart';
import 'nutrition_garden_screen.dart';
import 'story_library_screen.dart';
import 'sugar_detective_screen.dart';

class ChildHomeScreen extends ConsumerWidget {
  final ValueChanged<int>? onNavigateTab;
  final VoidCallback? onRequestParentMode;

  const ChildHomeScreen({
    super.key,
    this.onNavigateTab,
    this.onRequestParentMode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(profileProvider.select((p) => p.activeChild));
    final edu = ref.watch(childEducationProvider);
    final tracker = ref.watch(trackerProvider);

    final childName = child?.name ?? 'Teman Cehat';
    final water = tracker.waterGlasses;

    return Scaffold(
      backgroundColor: ChildColors.cream,
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context, childName, edu.xp, water),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.md,
                AppSpacing.pageGutter,
                96,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildCheckInBanner(context, tracker.childActivityCount),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Pilih Petualanganmu!',
                    style: ChildTypography.sectionTitle,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _AdventureCard(
                    emoji: '🌱',
                    title: 'Kebun Gizi',
                    subtitle:
                        'Tanam sayur & buah, siram, dan panen fakta gizi (${edu.harvestedPlantIds.length}/8)',
                    bg: ChildColors.gardenBg,
                    accent: ChildColors.gardenGreen,
                    onTap: () => _push(context, const NutritionGardenScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _AdventureCard(
                    emoji: '📖',
                    title: 'Buku Cerita',
                    subtitle:
                        '50 kisah detektif sehat bersama Rara & Dito (${edu.completedStoryIds.length}/50)',
                    bg: ChildColors.storyBg,
                    accent: ChildColors.storyTeal,
                    onTap: () => _push(context, const StoryLibraryScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _AdventureCard(
                    emoji: '🤸',
                    title: 'Gerak Yuk!',
                    subtitle:
                        '12 aktivitas seru agar badan kuat & bugar (${edu.completedMoveIds.length} hari ini)',
                    bg: ChildColors.berryBg,
                    accent: ChildColors.berryPurple,
                    onTap: () => _push(context, const MoveActiveScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _AdventureCard(
                    emoji: '🔍',
                    title: 'Detektif Gula',
                    subtitle:
                        'Bandingkan jajanan & hitung sendok gula (${edu.solvedSugarIds.length}/12)',
                    bg: AppColors.primarySoft,
                    accent: AppColors.primary,
                    onTap: () => _push(context, const SugarDetectiveScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _AdventureCard(
                    emoji: '🍽️',
                    title: 'Piring Sehat Nimbo',
                    subtitle: 'Susun piring makan seimbang bersama Nimbo',
                    bg: ChildColors.skyBg,
                    accent: ChildColors.skyWater,
                    onTap: () => _push(context, const PlayLabGameScreen()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String childName,
    int xp,
    int water,
  ) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        topInset + AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Petualangan Sehat',
                      style: ChildTypography.caption.copyWith(
                        color: AppColors.headerSubtitle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Halo, $childName! 👋',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ChildTypography.heroTitle.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Mode Orang Tua',
                onPressed: onRequestParentMode,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.onPrimary.withValues(alpha: 0.2),
                  foregroundColor: AppColors.onPrimary,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.lock_person_outlined),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _StatPill(emoji: '⭐', label: '$xp Bintang XP'),
              _StatPill(emoji: '💧', label: '$water/8 Gelas Air'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckInBanner(BuildContext context, int todayCount) {
    return Semantics(
      button: true,
      label: 'Catat Kegiatanku hari ini',
      excludeSemantics: true,
      child: Material(
        color: ChildColors.honey,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          onTap: () => onNavigateTab?.call(2),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const Text('📝', style: TextStyle(fontSize: 34)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catat Kegiatanku',
                        style: ChildTypography.cardTitle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        todayCount == 0
                            ? 'Sudah minum air atau makan sayur hari ini? Catat yuk!'
                            : 'Hebat! $todayCount kegiatan sudah tercatat hari ini.',
                        style: ChildTypography.body.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded, color: ChildColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class _StatPill extends StatelessWidget {
  final String emoji;
  final String label;

  const _StatPill({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ChildColors.honey,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: ChildColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdventureCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  const _AdventureCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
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
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
              border: Border.all(color: ChildColors.border, width: 1.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 30)),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: ChildTypography.cardTitle),
                      const SizedBox(height: 2),
                      Text(subtitle, style: ChildTypography.caption),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: accent, size: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
