import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../data/child_sugar_catalog.dart';
import '../../providers/app_mode_provider.dart';
import '../../providers/app_providers.dart';
import '../shell/main_shell_screen.dart';
import 'nutrition_garden_screen.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(profileProvider.select((p) => p.activeChild));
    final edu = ref.watch(childEducationProvider);
    final tracker = ref.watch(trackerProvider);
    final topInset = MediaQuery.paddingOf(context).top;

    final missions = edu.dailyMissions(
      waterGlasses: tracker.waterGlasses,
      childActivityCount: tracker.childActivityCount,
    );

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        body: ListView(
          padding: const EdgeInsets.only(bottom: 96),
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
                    child?.name ?? 'Teman Cehat',
                    style: ChildTypography.caption.copyWith(
                      color: AppColors.headerSubtitle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${edu.xp} Bintang XP',
                    style: ChildTypography.heroTitle.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${edu.unlockedBadgeIds.length} dari ${ChildSugarCatalog.badges.length} lencana terbuka',
                    style: ChildTypography.caption.copyWith(
                      color: AppColors.headerSubtitle,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.pageGutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Misi Harian', style: ChildTypography.sectionTitle),
                  const SizedBox(height: AppSpacing.xs),
                  for (final m in missions) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: m.isCompleted
                            ? ChildColors.gardenBg
                            : ChildColors.paper,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: m.isCompleted
                              ? ChildColors.gardenGreen
                              : ChildColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(m.emoji, style: const TextStyle(fontSize: 22)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  m.title,
                                  style: ChildTypography.cardTitle.copyWith(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Text(
                                m.isCompleted
                                    ? '✓ Selesai'
                                    : '${m.current}/${m.target}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: m.isCompleted
                                      ? ChildColors.gardenGreen
                                      : AppColors.primary,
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
                              backgroundColor: ChildColors.border,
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
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Koleksi Lencana', style: ChildTypography.sectionTitle),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                const NutritionGardenScreen(initialTab: 1),
                          ),
                        ),
                        child: const Text('Buku Panen'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: ChildSugarCatalog.badges.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.35,
                    ),
                    itemBuilder: (_, i) {
                      final badge = ChildSugarCatalog.badges[i];
                      final unlocked =
                          edu.unlockedBadgeIds.contains(badge.id);
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: unlocked
                              ? ChildColors.honey.withValues(alpha: 0.35)
                              : ChildColors.paper,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: unlocked
                                ? ChildColors.tangerine
                                : ChildColors.border,
                            width: unlocked ? 2 : 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              unlocked ? badge.emoji : '🔒',
                              style: const TextStyle(fontSize: 28),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              badge.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: ChildTypography.cardTitle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              badge.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: ChildTypography.caption.copyWith(
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton.icon(
                    onPressed: () => _returnToParentMode(context, ref),
                    icon: const Icon(Icons.lock_person_outlined),
                    label: const Text('Kembali ke Mode Orang Tua'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
