import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/child_assets.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../data/child_sugar_catalog.dart';
import '../../data/models/child_education_models.dart';
import '../../providers/app_providers.dart';
import '../shell/main_shell_screen.dart';
import 'nutrition_garden_screen.dart';
import 'widgets/child_section_header.dart';
import 'widgets/parent_gate_sheet.dart';

class ChildRewardsScreen extends ConsumerWidget {
  const ChildRewardsScreen({super.key});

  Future<void> _returnToParentMode(BuildContext context, WidgetRef ref) async {
    final allowed = await ParentGateSheet.show(context);
    if (!allowed || !context.mounted) return;
    await ref.read(appModeProvider).setMode(AppMode.parent);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
    );
  }

  ({String title, String emoji, int nextTarget, double progress}) _rankForXp(
    int xp,
  ) {
    if (xp >= 300) {
      return (
        title: 'Pahlawan Sehat',
        emoji: '🏆',
        nextTarget: 300,
        progress: 1.0,
      );
    }
    if (xp >= 150) {
      return (
        title: 'Jagoan Gizi',
        emoji: '🦸',
        nextTarget: 300,
        progress: ((xp - 150) / 150).clamp(0.0, 1.0),
      );
    }
    if (xp >= 50) {
      return (
        title: 'Sahabat Sehat',
        emoji: '⭐',
        nextTarget: 150,
        progress: ((xp - 50) / 100).clamp(0.0, 1.0),
      );
    }
    return (
      title: 'Penjelajah Pemula',
      emoji: '🌱',
      nextTarget: 50,
      progress: (xp / 50).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(profileProvider.select((p) => p.activeChild));
    final edu = ref.watch(childEducationProvider);
    final tracker = ref.watch(trackerProvider);

    final missions = edu.dailyMissions(
      waterGlasses: tracker.waterGlasses,
      childActivityCount: tracker.childActivityCount,
    );
    final completedMissions = missions.where((m) => m.isCompleted).length;
    final rank = _rankForXp(edu.xp);
    final totalBadges = ChildSugarCatalog.badges.length;

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        body: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            ChildLayeredHeader(
              badgeText: child?.name ?? 'Teman Cehat',
              title: '${edu.xp} Bintang XP',
              subtitle:
                  '${edu.unlockedBadgeIds.length} dari $totalBadges lencana terbuka',
              illustrationAsset: ChildAssets.rewardsTrophy,
              fallbackEmoji: '🏆',
              illustrationBg: const Color(0xFFFFF3C4),
              backdropBottomInset: 62,
              overlapCard: _buildRankSummaryCard(
                xp: edu.xp,
                rankTitle: rank.title,
                rankEmoji: rank.emoji,
                nextTarget: rank.nextTarget,
                progress: rank.progress,
                completedMissions: completedMissions,
                totalMissions: missions.length,
                unlockedBadges: edu.unlockedBadgeIds.length,
                totalBadges: totalBadges,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.md,
                AppSpacing.pageGutter,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Misi Harian', style: ChildTypography.sectionTitle),
                  const SizedBox(height: AppSpacing.xs),
                  for (final m in missions) ...[
                    _buildMissionCard(m),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Koleksi Lencana',
                          style: ChildTypography.sectionTitle,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                const NutritionGardenScreen(initialTab: 1),
                          ),
                        ),
                        icon: const Icon(Icons.menu_book_rounded, size: 18),
                        label: const Text('Buku Panen'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _buildBadgeGrid(edu.unlockedBadgeIds),
                  const SizedBox(height: AppSpacing.lg),
                  _buildParentModeCard(context, ref),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankSummaryCard({
    required int xp,
    required String rankTitle,
    required String rankEmoji,
    required int nextTarget,
    required double progress,
    required int completedMissions,
    required int totalMissions,
    required int unlockedBadges,
    required int totalBadges,
  }) {
    final isMaxRank = xp >= 300;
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
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ChildColors.honey,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(rankEmoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gelar Saat Ini',
                      style: ChildTypography.caption.copyWith(fontSize: 11),
                    ),
                    Text(rankTitle, style: ChildTypography.cardTitle),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: ChildColors.softOrange,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isMaxRank ? 'Level Maks!' : '$xp/$nextTarget XP',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: ChildColors.primaryDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: ChildColors.softOrange2,
              valueColor: const AlwaysStoppedAnimation<Color>(
                ChildColors.tangerine,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _RewardMiniPill(
                emoji: '🎯',
                label: '$completedMissions/$totalMissions Misi Selesai',
                bg: ChildColors.gardenBg,
                fg: ChildColors.gardenGreen,
              ),
              _RewardMiniPill(
                emoji: '🏅',
                label: '$unlockedBadges/$totalBadges Lencana',
                bg: ChildColors.softOrange,
                fg: ChildColors.primaryDeep,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMissionCard(DailyMission m) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: m.isCompleted ? ChildColors.gardenBg : ChildColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: m.isCompleted
              ? ChildColors.gardenGreen.withValues(alpha: 0.6)
              : ChildColors.border,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: m.isCompleted
                  ? ChildColors.paper
                  : ChildColors.softOrange,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(m.emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        m.title,
                        style: ChildTypography.cardTitle.copyWith(
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: m.isCompleted
                            ? ChildColors.gardenGreen
                            : ChildColors.softOrange,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        m.isCompleted
                            ? '✓ Selesai'
                            : '${m.current}/${m.target}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: m.isCompleted
                              ? Colors.white
                              : ChildColors.primaryDeep,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: m.progress,
                    minHeight: 7,
                    backgroundColor: m.isCompleted
                        ? ChildColors.paper
                        : ChildColors.softOrange2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      m.isCompleted
                          ? ChildColors.gardenGreen
                          : ChildColors.tangerine,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeGrid(Set<String> unlockedBadgeIds) {
    final badges = ChildSugarCatalog.badges;
    return LayoutBuilder(
      builder: (context, constraints) {
        final singleCol = constraints.maxWidth < 300;
        if (singleCol) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final badge in badges) ...[
                _buildBadgeCard(badge, unlockedBadgeIds.contains(badge.id)),
                const SizedBox(height: 10),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (int i = 0; i < badges.length; i += 2) {
          final left = badges[i];
          final right = (i + 1 < badges.length) ? badges[i + 1] : null;
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildBadgeCard(
                      left,
                      unlockedBadgeIds.contains(left.id),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: right != null
                        ? _buildBadgeCard(
                            right,
                            unlockedBadgeIds.contains(right.id),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
          if (i + 2 < badges.length) {
            rows.add(const SizedBox(height: 10));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }

  Widget _buildBadgeCard(ChildBadge badge, bool unlocked) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked ? const Color(0xFFFFF3C4) : ChildColors.paper,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: unlocked ? ChildColors.tangerine : ChildColors.border,
          width: unlocked ? 2 : 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: unlocked ? ChildColors.honey : ChildColors.cream,
              shape: BoxShape.circle,
              border: Border.all(
                color: unlocked
                    ? ChildColors.tangerine
                    : ChildColors.border,
              ),
            ),
            child: Text(
              unlocked ? badge.emoji : '🔒',
              style: const TextStyle(fontSize: 26),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: unlocked ? ChildColors.paper : ChildColors.cream,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              unlocked ? 'Terbuka' : 'Terkunci',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: unlocked
                    ? ChildColors.primaryDeep
                    : ChildColors.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            badge.title,
            textAlign: TextAlign.center,
            style: ChildTypography.cardTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 3),
          Text(
            badge.description,
            textAlign: TextAlign.center,
            style: ChildTypography.caption.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildParentModeCard(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: ChildColors.softOrange,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        border: Border.all(color: ChildColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pengaturan Orang Tua',
            style: ChildTypography.cardTitle.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Ingin melihat laporan tumbuh kembang & skrining? Minta Ayah atau Bunda membuka Mode Orang Tua.',
            style: ChildTypography.caption,
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => _returnToParentMode(context, ref),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_person_outlined),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Kembali ke Mode Orang Tua',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardMiniPill extends StatelessWidget {
  final String emoji;
  final String label;
  final Color bg;
  final Color fg;

  const _RewardMiniPill({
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
