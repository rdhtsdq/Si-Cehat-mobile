import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../providers/app_providers.dart';
import '../education/playlab_game_screen.dart';
import '../market/mini_market_screen.dart';
import 'move_active_screen.dart';
import 'nutrition_garden_screen.dart';
import 'story_library_screen.dart';
import 'sugar_detective_screen.dart';

class ChildPlayHubScreen extends ConsumerWidget {
  const ChildPlayHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edu = ref.watch(childEducationProvider);
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: ChildColors.cream,
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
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
                  Text(
                    'Media Edukasi Interaktif',
                    style: ChildTypography.caption.copyWith(
                      color: AppColors.headerSubtitle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Belajar & Bermain',
                    style: ChildTypography.heroTitle.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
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
                  _HubTile(
                    emoji: '🌱',
                    title: 'Kebun Gizi',
                    badge: '${edu.harvestedPlantIds.length}/8 Dipanen',
                    description: 'Tanam sayur & buah, siram, dan panen fakta gizinya.',
                    bg: ChildColors.gardenBg,
                    accent: ChildColors.gardenGreen,
                    onTap: () => _push(context, const NutritionGardenScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _HubTile(
                    emoji: '📖',
                    title: 'Buku Cerita',
                    badge: '${edu.completedStoryIds.length}/50 Selesai',
                    description: 'Pecahkan 50 misteri makanan & kesehatan bersama Rara & Dito.',
                    bg: ChildColors.storyBg,
                    accent: ChildColors.storyTeal,
                    onTap: () => _push(context, const StoryLibraryScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _HubTile(
                    emoji: '🤸',
                    title: 'Gerak Yuk!',
                    badge: '12 Gerakan',
                    description: 'Ikuti animasi gerakan aktif bersama teman dan keluarga.',
                    bg: ChildColors.berryBg,
                    accent: ChildColors.berryPurple,
                    onTap: () => _push(context, const MoveActiveScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _HubTile(
                    emoji: '🔍',
                    title: 'Detektif Gula',
                    badge: '${edu.solvedSugarIds.length}/12 Tantangan',
                    description: 'Bandingkan takaran sendok gula pada jajanan & minuman.',
                    bg: AppColors.primarySoft,
                    accent: AppColors.primary,
                    onTap: () => _push(context, const SugarDetectiveScreen()),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Permainan Tambahan', style: ChildTypography.sectionTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _HubTile(
                    emoji: '🍽️',
                    title: 'Piring Sehat Nimbo',
                    badge: 'PlayLab',
                    description: 'Susun 4 kuadran piring sehat seimbang.',
                    bg: ChildColors.skyBg,
                    accent: ChildColors.skyWater,
                    onTap: () => _push(context, const PlayLabGameScreen()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _HubTile(
                    emoji: '🛒',
                    title: 'Mini Market',
                    badge: 'Belanja Cerdas',
                    description: 'Pilih bahan makanan segar & masak menu bergizi.',
                    bg: ChildColors.honey.withValues(alpha: 0.35),
                    accent: ChildColors.ink,
                    onTap: () => _push(context, const MiniMarketScreen()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class _HubTile extends StatelessWidget {
  final String emoji;
  final String title;
  final String badge;
  final String description;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  const _HubTile({
    required this.emoji,
    required this.title,
    required this.badge,
    required this.description,
    required this.bg,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(title, style: ChildTypography.cardTitle),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(description, style: ChildTypography.caption),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_ios_rounded, size: 18, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
