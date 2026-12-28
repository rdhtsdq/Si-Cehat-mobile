import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/child_assets.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../providers/app_providers.dart';
import '../education/playlab_game_screen.dart';
import 'buku_cerita_web_screen.dart';
import 'kebun_gizi_web_screen.dart';
import 'move_active_screen.dart';
import 'sugar_detective_screen.dart';
import 'widgets/child_adventure_cards.dart';
import 'widgets/child_section_header.dart';

enum _HubFilter { all, games, storiesAndMove }

class ChildPlayHubScreen extends ConsumerStatefulWidget {
  const ChildPlayHubScreen({super.key});

  @override
  ConsumerState<ChildPlayHubScreen> createState() => _ChildPlayHubScreenState();
}

class _ChildPlayHubScreenState extends ConsumerState<ChildPlayHubScreen> {
  _HubFilter _filter = _HubFilter.all;

  @override
  Widget build(BuildContext context) {
    final edu = ref.watch(childEducationProvider);

    final showGames =
        _filter == _HubFilter.all || _filter == _HubFilter.games;
    final showStoriesAndMove =
        _filter == _HubFilter.all || _filter == _HubFilter.storiesAndMove;
    final sugarProgress = (edu.solvedSugarIds.length / 12).clamp(0.0, 1.0);
    final moveProgress = (edu.completedMoveIds.length / 12).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: ChildColors.cream,
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChildLayeredHeader(
              badgeText: 'Media Edukasi Interaktif',
              title: 'Belajar & Bermain',
              subtitle: 'Pilih permainan, cerita, dan gerakan seru!',
              illustrationAsset: ChildAssets.belajarHub,
              fallbackEmoji: '🧩',
              illustrationBg: ChildColors.softOrange,
              backdropBottomInset: 54,
              overlapCard: _buildSummaryAndFilterCard(
                xp: edu.xp,
                solvedSugar: edu.solvedSugarIds.length,
                completedMoves: edu.completedMoveIds.length,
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
                  if (showGames) ...[
                    Text(
                      'Sorotan Permainan',
                      style: ChildTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _HeroGameShowcaseCard(
                      assetPath: ChildAssets.kebunGizi,
                      fallbackEmoji: '🌱',
                      badge: 'WEB GAME · 16-BIT',
                      title: 'Kebun Gizi Pixel',
                      description:
                          'Tanam & panen 10 sayur 16-bit sambil kenali manfaat gizinya.',
                      ctaLabel: 'Main Sekarang',
                      bg: ChildColors.gardenBg,
                      accent: ChildColors.gardenGreen,
                      onTap: () => _push(context, const KebunGiziWebScreen()),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (showStoriesAndMove) ...[
                    Text(
                      'Cerita & Gerak Aktif',
                      style: ChildTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildTwoColumnPair(
                      left: _VisualLearningCard(
                        assetPath: ChildAssets.bukuCerita,
                        fallbackEmoji: '📖',
                        badge: '15 Cerita',
                        title: 'Buku Cerita',
                        description:
                            'Kisah detektif sehat bercabang bersama Rara & Dito.',
                        ctaLabel: 'Baca Cerita',
                        bg: ChildColors.storyBg,
                        accent: ChildColors.storyTeal,
                        onTap: () =>
                            _push(context, const BukuCeritaWebScreen()),
                      ),
                      right: _VisualLearningCard(
                        assetPath: ChildAssets.gerakYuk,
                        fallbackEmoji: '🤸',
                        badge: '${edu.completedMoveIds.length}/12 Gerak',
                        title: 'Gerak Yuk!',
                        description:
                            'Ikuti gerakan aktif ceria agar badan kuat & bugar.',
                        ctaLabel: 'Mulai Gerak',
                        bg: ChildColors.berryBg,
                        accent: ChildColors.berryPurple,
                        progress: moveProgress,
                        onTap: () => _push(context, const MoveActiveScreen()),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (showGames) ...[
                    Text(
                      'Tantangan & Piring Sehat',
                      style: ChildTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildTwoColumnPair(
                      left: _VisualLearningCard(
                        assetPath: ChildAssets.detektifGula,
                        fallbackEmoji: '🔍',
                        badge: '${edu.solvedSugarIds.length}/12 Gula',
                        title: 'Detektif Gula',
                        description:
                            'Bandingkan takaran sendok gula pada jajanan.',
                        ctaLabel: 'Tantang',
                        bg: ChildColors.softOrange,
                        accent: ChildColors.primaryDeep,
                        progress: sugarProgress,
                        onTap: () =>
                            _push(context, const SugarDetectiveScreen()),
                      ),
                      right: _VisualLearningCard(
                        assetPath: ChildAssets.piringNimbo,
                        fallbackEmoji: '🍽️',
                        badge: 'PlayLab',
                        title: 'Piring Sehat Nimbo',
                        description:
                            'Susun 4 kuadran piring makan sehat seimbang.',
                        ctaLabel: 'Susun Piring',
                        bg: ChildColors.skyBg,
                        accent: ChildColors.skyWater,
                        onTap: () => _push(context, const PlayLabGameScreen()),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTwoColumnPair({
    required Widget left,
    required Widget right,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 300) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              left,
              const SizedBox(height: AppSpacing.sm),
              right,
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: left),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: right),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryAndFilterCard({
    required int xp,
    required int solvedSugar,
    required int completedMoves,
  }) {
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
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _MiniStatChip(
                emoji: '⭐',
                label: '$xp XP',
                bg: ChildColors.honey,
                fg: ChildColors.ink,
              ),
              _MiniStatChip(
                emoji: '🔍',
                label: '$solvedSugar/12 Gula',
                bg: ChildColors.softOrange,
                fg: ChildColors.primaryDeep,
              ),
              _MiniStatChip(
                emoji: '🤸',
                label: '$completedMoves Gerak',
                bg: ChildColors.berryBg,
                fg: ChildColors.berryPurple,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _FilterPill(
                label: 'Semua',
                selected: _filter == _HubFilter.all,
                onTap: () => setState(() => _filter = _HubFilter.all),
              ),
              _FilterPill(
                label: 'Permainan',
                selected: _filter == _HubFilter.games,
                onTap: () => setState(() => _filter = _HubFilter.games),
              ),
              _FilterPill(
                label: 'Cerita & Gerak',
                selected: _filter == _HubFilter.storiesAndMove,
                onTap: () =>
                    setState(() => _filter = _HubFilter.storiesAndMove),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class _MiniStatChip extends StatelessWidget {
  final String emoji;
  final String label;
  final Color bg;
  final Color fg;

  const _MiniStatChip({
    required this.emoji,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? ChildColors.primary : ChildColors.softOrange,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: selected
                    ? ChildColors.onPrimary
                    : ChildColors.primaryDeep,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tall full-width illustrated game showcase card with a generous top artwork stage.
class _HeroGameShowcaseCard extends StatelessWidget {
  final String assetPath;
  final String fallbackEmoji;
  final String badge;
  final String title;
  final String description;
  final String ctaLabel;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  const _HeroGameShowcaseCard({
    required this.assetPath,
    required this.fallbackEmoji,
    required this.badge,
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.bg,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $description',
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
              border: Border.all(
                color: accent.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    ChildIllustrationBox(
                      assetPath: assetPath,
                      fallbackEmoji: fallbackEmoji,
                      bg: bg,
                      height: 152,
                      width: double.infinity,
                      radius: 18,
                      fit: BoxFit.contain,
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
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
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: ChildTypography.sectionTitle.copyWith(
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: ChildTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                ctaLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.play_arrow_rounded,
                              size: 18,
                              color: Colors.white,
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
        ),
      ),
    );
  }
}

/// Tall 2-column pastel showcase card with artwork stage, optional progress bar,
/// and bottom pill action button.
class _VisualLearningCard extends StatelessWidget {
  final String assetPath;
  final String fallbackEmoji;
  final String badge;
  final String title;
  final String description;
  final String ctaLabel;
  final Color bg;
  final Color accent;
  final double? progress;
  final VoidCallback onTap;

  const _VisualLearningCard({
    required this.assetPath,
    required this.fallbackEmoji,
    required this.badge,
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.bg,
    required this.accent,
    this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $badge. $description',
      excludeSemantics: true,
      child: Material(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
              border: Border.all(
                color: accent.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChildIllustrationBox(
                  assetPath: assetPath,
                  fallbackEmoji: fallbackEmoji,
                  bg: bg,
                  height: 112,
                  radius: 16,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: AppSpacing.xs),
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
                const SizedBox(height: 3),
                Text(
                  description,
                  style: ChildTypography.caption.copyWith(fontSize: 11),
                ),
                if (progress != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: bg,
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                ],
                const Spacer(),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                        size: 15,
                        color: accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
