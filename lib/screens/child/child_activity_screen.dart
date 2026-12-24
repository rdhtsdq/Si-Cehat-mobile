import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../providers/app_providers.dart';

class _HabitAction {
  final String title;
  final String category;
  final String emoji;
  final int durationMinutes;
  final bool isHydration;

  const _HabitAction({
    required this.title,
    required this.category,
    required this.emoji,
    this.durationMinutes = 0,
    this.isHydration = false,
  });
}

class ChildActivityScreen extends ConsumerStatefulWidget {
  const ChildActivityScreen({super.key});

  @override
  ConsumerState<ChildActivityScreen> createState() =>
      _ChildActivityScreenState();
}

class _ChildActivityScreenState extends ConsumerState<ChildActivityScreen> {
  String _selectedMood = 'Senang 😊';

  static const List<String> _moods = [
    'Senang 😊',
    'Semangat 🤩',
    'Tenang 😌',
    'Lelah 😴',
  ];

  static const List<_HabitAction> _habits = [
    _HabitAction(
      title: 'Minum Air Putih',
      category: 'Hidrasi Sehat',
      emoji: '💧',
      isHydration: true,
    ),
    _HabitAction(
      title: 'Makan Sehat',
      category: 'Gizi Seimbang',
      emoji: '🍽️',
    ),
    _HabitAction(
      title: 'Makan Sayur / Buah',
      category: 'Gizi Seimbang',
      emoji: '🥦',
    ),
    _HabitAction(
      title: 'Main Aktif',
      category: 'Aktivitas Fisik',
      emoji: '🏃',
      durationMinutes: 20,
    ),
    _HabitAction(
      title: 'Tidur / Istirahat',
      category: 'Istirahat',
      emoji: '😴',
      durationMinutes: 30,
    ),
    _HabitAction(
      title: 'Sikat Gigi & Cuci Tangan',
      category: 'Kebiasaan Sehat',
      emoji: '🪥',
    ),
  ];

  Future<void> _logHabit(_HabitAction habit) async {
    final childId = ref.read(profileProvider).activeChild?.id ?? 1;
    final tracker = ref.read(trackerProvider);

    await tracker.logChildHabit(
      childId: childId,
      title: habit.title,
      category: habit.category,
      durationMinutes: habit.durationMinutes,
      notes: 'Perasaan anak: $_selectedMood',
      incrementWaterIfHydration: habit.isHydration,
    );

    await ref.read(childEducationProvider).syncActivityBadges(
          waterGlasses: tracker.waterGlasses,
          childActivityCount: tracker.childActivityCount,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${habit.emoji} "${habit.title}" sudah dicatat!'),
        ),
      );
    }
  }

  Future<void> _addWaterGlass() async {
    final childId = ref.read(profileProvider).activeChild?.id ?? 1;
    final tracker = ref.read(trackerProvider);
    await tracker.incrementWater(childId);
    await ref.read(childEducationProvider).syncActivityBadges(
          waterGlasses: tracker.waterGlasses,
          childActivityCount: tracker.childActivityCount,
        );
  }

  @override
  Widget build(BuildContext context) {
    final tracker = ref.watch(trackerProvider);
    final childActs = tracker.childActivities;
    final water = tracker.waterGlasses;
    final topInset = MediaQuery.paddingOf(context).top;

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
                    'Terhubung ke Mode Orang Tua',
                    style: ChildTypography.caption.copyWith(
                      color: AppColors.headerSubtitle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kegiatanku Hari Ini ⭐',
                    style: ChildTypography.heroTitle.copyWith(
                      color: AppColors.onPrimary,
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
                  _buildWaterCard(water),
                  const SizedBox(height: AppSpacing.md),
                  Text('Bagaimana perasaanmu?', style: ChildTypography.cardTitle),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _moods.map((mood) {
                      final selected = _selectedMood == mood;
                      return ChoiceChip(
                        label: Text(mood),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedMood = mood),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Ketuk yang Sudah Kamu Lakukan:',
                    style: ChildTypography.sectionTitle,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth < 320 ? 1 : 2;
                      final cardWidth =
                          (constraints.maxWidth - 10 * (columns - 1)) / columns;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _habits.map((h) {
                          return SizedBox(
                            width: cardWidth,
                            child: Semantics(
                              button: true,
                              label: 'Catat ${h.title}',
                              excludeSemantics: true,
                              child: Material(
                                color: ChildColors.paper,
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => _logHabit(h),
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minHeight: ChildSizes.touchTarget + 24,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: ChildColors.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          h.emoji,
                                          style: const TextStyle(fontSize: 30),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          h.title,
                                          textAlign: TextAlign.center,
                                          style: ChildTypography.cardTitle
                                              .copyWith(fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Tercatat Hari Ini (${childActs.length})',
                    style: ChildTypography.sectionTitle,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (childActs.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: ChildColors.paper,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: ChildColors.border),
                      ),
                      child: Text(
                        'Belum ada catatan hari ini. Yuk ketuk tombol di atas setelah minum air atau makan sayur!',
                        style: ChildTypography.body,
                      ),
                    )
                  else
                    for (final act in childActs)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ChildColors.paper,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: ChildColors.border),
                        ),
                        child: Row(
                          children: [
                            const Text('✅', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    act.title,
                                    style: ChildTypography.cardTitle.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    act.durationMinutes > 0
                                        ? '${act.category} · ${act.durationMinutes} mnt'
                                        : act.category,
                                    style: ChildTypography.caption,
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
          ],
        ),
      ),
    );
  }

  Widget _buildWaterCard(int water) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: ChildColors.skyBg,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        border: Border.all(color: ChildColors.skyWater.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text('💧', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Minum Air Putih', style: ChildTypography.cardTitle),
                    Text(
                      '$water dari 8 gelas hari ini',
                      style: ChildTypography.caption.copyWith(
                        color: ChildColors.skyWater,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(8, (i) {
              final filled = i < water;
              return Text(
                filled ? '🥛' : '🫗',
                style: TextStyle(
                  fontSize: 22,
                  color: filled ? null : ChildColors.inkMuted,
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            onPressed: _addWaterGlass,
            style: FilledButton.styleFrom(
              backgroundColor: ChildColors.skyWater,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('+1 Gelas Air'),
          ),
        ],
      ),
    );
  }
}
