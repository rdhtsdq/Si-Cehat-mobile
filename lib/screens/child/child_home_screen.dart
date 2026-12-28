import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/child_assets.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../data/child_sugar_catalog.dart';
import '../../providers/app_providers.dart';
import '../education/playlab_game_screen.dart';
import 'buku_cerita_web_screen.dart';
import 'kebun_gizi_web_screen.dart';
import 'move_active_screen.dart';
import 'sugar_detective_screen.dart';
import 'widgets/child_adventure_cards.dart';
import 'widgets/child_daily_progress_card.dart';

class ChildHomeScreen extends ConsumerWidget {
  final ValueChanged<int>? onNavigateTab;
  final VoidCallback? onRequestParentMode;

  const ChildHomeScreen({
    super.key,
    this.onNavigateTab,
    this.onRequestParentMode,
  });

  Future<void> _addWaterGlass(BuildContext context, WidgetRef ref) async {
    final childId = ref.read(profileProvider).activeChild?.id ?? 1;
    final tracker = ref.read(trackerProvider);
    await tracker.incrementWater(childId);
    await ref.read(childEducationProvider).syncActivityBadges(
          waterGlasses: tracker.waterGlasses,
          childActivityCount: tracker.childActivityCount,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '💧 Hebat! Minum air hari ini jadi ${tracker.waterGlasses}/8 gelas.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(profileProvider.select((p) => p.activeChild));
    final edu = ref.watch(childEducationProvider);
    final tracker = ref.watch(trackerProvider);

    final childName = child?.name ?? 'Teman Cehat';
    final water = tracker.waterGlasses;
    final missions = edu.dailyMissions(
      waterGlasses: water,
      childActivityCount: tracker.childActivityCount,
    );
    final completedMissions = missions.where((m) => m.isCompleted).length;

    return Scaffold(
      backgroundColor: ChildColors.cream,
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroAndProgress(
              context: context,
              ref: ref,
              childName: childName,
              xp: edu.xp,
              unlockedBadges: edu.unlockedBadgeIds.length,
              totalBadges: ChildSugarCatalog.badges.length,
              water: water,
              completedMissions: completedMissions,
              totalMissions: missions.length,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.sm,
                AppSpacing.pageGutter,
                96,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildCheckInBanner(context, tracker.childActivityCount),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Petualangan Seru',
                          style: ChildTypography.sectionTitle,
                        ),
                      ),
                      TextButton(
                        onPressed: () => onNavigateTab?.call(1),
                        style: TextButton.styleFrom(
                          foregroundColor: ChildColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          textStyle: ChildTypography.caption.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        child: const Text('Lihat semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ChildFeaturedAdventureCard(
                    badge: 'UNGGULAN',
                    title: 'Kebun Gizi Pixel',
                    subtitle: 'Tanam & panen 10 sayur pixel 16-bit!',
                    ctaLabel: 'Main Sekarang',
                    assetPath: ChildAssets.kebunGizi,
                    fallbackEmoji: '🌱',
                    bg: ChildColors.gardenBg,
                    accent: ChildColors.gardenGreen,
                    onTap: () => _push(context, const KebunGiziWebScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ChildAdventureGridCard(
                            title: 'Buku Cerita',
                            badge: '15 kisah',
                            subtitle: 'Detektif sehat Rara & Dito',
                            assetPath: ChildAssets.bukuCerita,
                            fallbackEmoji: '📖',
                            bg: ChildColors.storyBg,
                            accent: ChildColors.storyTeal,
                            onTap: () =>
                                _push(context, const BukuCeritaWebScreen()),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: ChildAdventureGridCard(
                            title: 'Gerak Yuk!',
                            badge: '${edu.completedMoveIds.length}/12 hari ini',
                            subtitle: 'Aktivitas gerak ceria',
                            assetPath: ChildAssets.gerakYuk,
                            fallbackEmoji: '🤸',
                            bg: ChildColors.berryBg,
                            accent: ChildColors.berryPurple,
                            onTap: () =>
                                _push(context, const MoveActiveScreen()),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ChildAdventureGridCard(
                            title: 'Detektif Gula',
                            badge: '${edu.solvedSugarIds.length}/12 selesai',
                            subtitle: 'Hitung sendok gula jajanan',
                            assetPath: ChildAssets.detektifGula,
                            fallbackEmoji: '🔍',
                            bg: ChildColors.softOrange,
                            accent: ChildColors.primaryDeep,
                            onTap: () =>
                                _push(context, const SugarDetectiveScreen()),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: ChildAdventureGridCard(
                            title: 'Piring Sehat Nimbo',
                            badge: 'PlayLab',
                            subtitle: 'Susun piring seimbang',
                            assetPath: ChildAssets.piringNimbo,
                            fallbackEmoji: '🍽️',
                            bg: ChildColors.skyBg,
                            accent: ChildColors.skyWater,
                            onTap: () =>
                                _push(context, const PlayLabGameScreen()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroAndProgress({
    required BuildContext context,
    required WidgetRef ref,
    required String childName,
    required int xp,
    required int unlockedBadges,
    required int totalBadges,
    required int water,
    required int completedMissions,
    required int totalMissions,
  }) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        // Layered header backdrop extends behind the top portion of the
        // daily progress card without fixed-height clipping on large text.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: 72,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(32),
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: ChildColors.primary,
              ),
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
                AppSpacing.md,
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
                            color: ChildColors.onPrimary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Petualangan Sehat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ChildTypography.caption.copyWith(
                              color: ChildColors.headerSubtitle,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton(
                        tooltip: 'Mode Orang Tua',
                        onPressed: onRequestParentMode,
                        style: IconButton.styleFrom(
                          backgroundColor:
                              ChildColors.onPrimary.withValues(alpha: 0.2),
                          foregroundColor: ChildColors.onPrimary,
                          minimumSize: const Size(48, 48),
                        ),
                        icon: const Icon(Icons.lock_person_outlined),
                      ),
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
                              'Halo, $childName!',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: ChildTypography.heroTitle.copyWith(
                                color: ChildColors.onPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Yuk main sambil jaga tubuh tetap kuat!',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: ChildTypography.caption.copyWith(
                                color: ChildColors.headerSubtitle,
                              ),
                            ),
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
                        child: const ChildIllustrationBox(
                          assetPath: ChildAssets.heroKid,
                          fallbackEmoji: '👋',
                          bg: ChildColors.softOrange,
                          width: 82,
                          height: 82,
                          radius: 21,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageGutter,
              ),
              child: ChildDailyProgressCard(
                xp: xp,
                unlockedBadges: unlockedBadges,
                totalBadges: totalBadges,
                waterGlasses: water,
                completedMissions: completedMissions,
                totalMissions: totalMissions,
                onAddWater: () => _addWaterGlass(context, ref),
                onOpenRewards: () => onNavigateTab?.call(3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCheckInBanner(BuildContext context, int todayCount) {
    return Semantics(
      button: true,
      label: 'Catat Kegiatanku hari ini',
      excludeSemantics: true,
      child: Material(
        color: const Color(0xFFFFF3C4),
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          onTap: () => onNavigateTab?.call(2),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
              border: Border.all(
                color: ChildColors.honeyShadow.withValues(alpha: 0.55),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                const ChildIllustrationBox(
                  assetPath: ChildAssets.checkinJournal,
                  fallbackEmoji: '📝',
                  bg: Color(0xFFFFF3C4),
                  width: 64,
                  height: 64,
                  radius: 16,
                ),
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
                const SizedBox(width: AppSpacing.xs),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: ChildColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: ChildColors.onPrimary,
                    size: 20,
                  ),
                ),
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
