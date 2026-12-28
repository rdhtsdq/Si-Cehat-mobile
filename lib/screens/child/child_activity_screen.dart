import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/child_assets.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../providers/app_providers.dart';
import 'widgets/child_adventure_cards.dart';
import 'widgets/child_section_header.dart';

class _HabitAction {
  final String title;
  final String category;
  final String emoji;
  final int durationMinutes;
  final bool isHydration;
  final Color bg;
  final Color accent;

  const _HabitAction({
    required this.title,
    required this.category,
    required this.emoji,
    this.durationMinutes = 0,
    this.isHydration = false,
    required this.bg,
    required this.accent,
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
      bg: ChildColors.skyBg,
      accent: ChildColors.skyWater,
    ),
    _HabitAction(
      title: 'Makan Sehat',
      category: 'Gizi Seimbang',
      emoji: '🍽️',
      bg: ChildColors.softOrange,
      accent: ChildColors.primaryDeep,
    ),
    _HabitAction(
      title: 'Makan Sayur / Buah',
      category: 'Gizi Seimbang',
      emoji: '🥦',
      bg: ChildColors.gardenBg,
      accent: ChildColors.gardenGreen,
    ),
    _HabitAction(
      title: 'Main Aktif',
      category: 'Aktivitas Fisik',
      emoji: '🏃',
      durationMinutes: 20,
      bg: ChildColors.berryBg,
      accent: ChildColors.berryPurple,
    ),
    _HabitAction(
      title: 'Tidur / Istirahat',
      category: 'Istirahat',
      emoji: '😴',
      durationMinutes: 30,
      bg: ChildColors.storyBg,
      accent: ChildColors.storyTeal,
    ),
    _HabitAction(
      title: 'Sikat Gigi & Cuci Tangan',
      category: 'Kebiasaan Sehat',
      emoji: '🪥',
      bg: Color(0xFFFFF3C4),
      accent: ChildColors.primaryDeep,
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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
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

    final countsByTitle = <String, int>{};
    for (final act in childActs) {
      countsByTitle[act.title] = (countsByTitle[act.title] ?? 0) + 1;
    }

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        body: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            ChildLayeredHeader(
              badgeText: 'Terhubung ke Mode Orang Tua',
              title: 'Kegiatanku Hari Ini',
              subtitle: 'Catat kebiasaan baikmu biar makin sehat!',
              illustrationAsset: ChildAssets.checkinJournal,
              fallbackEmoji: '📝',
              illustrationBg: const Color(0xFFFFF3C4),
              backdropBottomInset: 68,
              overlapCard: _buildWaterCard(water),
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
                  _buildMoodCard(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Ketuk yang Sudah Kamu Lakukan:',
                    style: ChildTypography.sectionTitle,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildHabitGrid(countsByTitle),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tercatat Hari Ini (${childActs.length})',
                          style: ChildTypography.sectionTitle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (childActs.isEmpty)
                    _buildEmptyActivitiesCard()
                  else
                    _buildActivitiesListCard(childActs),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterCard(int water) {
    final ratio = (water / 8).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        border: Border.all(
          color: ChildColors.skyWater.withValues(alpha: 0.35),
          width: 1.5,
        ),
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
                  color: ChildColors.skyBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('💧', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Minum Air Putih', style: ChildTypography.cardTitle),
                    Text(
                      '$water dari 8 gelas hari ini',
                      style: ChildTypography.caption.copyWith(
                        color: ChildColors.skyWater,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: ChildColors.skyBg,
              valueColor: const AlwaysStoppedAnimation<Color>(
                ChildColors.skyWater,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(8, (i) {
              final filled = i < water;
              return AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: filled ? ChildColors.skyWater : ChildColors.skyBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: filled
                        ? ChildColors.skyWater
                        : ChildColors.skyWater.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  filled
                      ? Icons.water_drop_rounded
                      : Icons.water_drop_outlined,
                  size: 16,
                  color: filled ? Colors.white : ChildColors.skyWater,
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

  Widget _buildMoodCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        border: Border.all(color: ChildColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bagaimana perasaanmu?', style: ChildTypography.cardTitle),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _moods.map((mood) {
              final selected = _selectedMood == mood;
              return Semantics(
                button: true,
                selected: selected,
                label: mood,
                excludeSemantics: true,
                child: Material(
                  color: selected ? ChildColors.honey : ChildColors.cream,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => setState(() => _selectedMood = mood),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected
                              ? ChildColors.tangerineDark
                              : ChildColors.border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        mood,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          color: ChildColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitGrid(Map<String, int> countsByTitle) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final singleCol = constraints.maxWidth < 300;
        if (singleCol) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final h in _habits) ...[
                _buildHabitTile(h, countsByTitle[h.title] ?? 0),
                const SizedBox(height: 10),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (int i = 0; i < _habits.length; i += 2) {
          final left = _habits[i];
          final right = (i + 1 < _habits.length) ? _habits[i + 1] : null;
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildHabitTile(left, countsByTitle[left.title] ?? 0),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: right != null
                        ? _buildHabitTile(
                            right,
                            countsByTitle[right.title] ?? 0,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
          if (i + 2 < _habits.length) {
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

  Widget _buildHabitTile(_HabitAction h, int loggedCount) {
    final isDone = loggedCount > 0;
    return Semantics(
      button: true,
      label: 'Catat ${h.title}',
      excludeSemantics: true,
      child: Material(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _logHabit(h),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: ChildSizes.touchTarget + 44,
            ),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDone
                    ? h.accent.withValues(alpha: 0.65)
                    : ChildColors.border,
                width: isDone ? 2 : 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: h.bg,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(h.emoji, style: const TextStyle(fontSize: 24)),
                    ),
                    if (isDone)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: h.bg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${loggedCount}x ✓',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: h.accent,
                          ),
                        ),
                      )
                    else
                      Icon(
                        Icons.add_circle_outline_rounded,
                        size: 20,
                        color: h.accent,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  h.title,
                  style: ChildTypography.cardTitle.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  h.durationMinutes > 0
                      ? '${h.durationMinutes} menit'
                      : h.category,
                  style: ChildTypography.caption.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyActivitiesCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        border: Border.all(color: ChildColors.border, width: 1.5),
      ),
      child: Row(
        children: [
          const ChildIllustrationBox(
            assetPath: ChildAssets.checkinJournal,
            fallbackEmoji: '📝',
            bg: Color(0xFFFFF3C4),
            width: 58,
            height: 58,
            radius: 16,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Belum ada catatan hari ini. Yuk ketuk tombol di atas setelah minum air atau makan sayur!',
              style: ChildTypography.body.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesListCard(List<dynamic> childActs) {
    return Container(
      decoration: BoxDecoration(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        border: Border.all(color: ChildColors.border, width: 1.5),
      ),
      child: Column(
        children: [
          for (int i = 0; i < childActs.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ChildColors.gardenBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: ChildColors.gardenGreen,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          childActs[i].title as String,
                          style: ChildTypography.cardTitle.copyWith(
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          (childActs[i].durationMinutes as int) > 0
                              ? '${childActs[i].category} · ${childActs[i].durationMinutes} mnt'
                              : childActs[i].category as String,
                          style: ChildTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (i < childActs.length - 1)
              const Divider(
                height: 1,
                indent: 14,
                endIndent: 14,
                color: ChildColors.border,
              ),
          ],
        ],
      ),
    );
  }
}
