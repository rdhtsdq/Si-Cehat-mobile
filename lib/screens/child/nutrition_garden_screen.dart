import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../data/child_garden_catalog.dart';
import '../../data/models/child_education_models.dart';
import '../../providers/app_providers.dart';

class NutritionGardenScreen extends ConsumerStatefulWidget {
  final int initialTab;

  const NutritionGardenScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<NutritionGardenScreen> createState() =>
      _NutritionGardenScreenState();
}

class _NutritionGardenScreenState extends ConsumerState<NutritionGardenScreen> {
  late int _tabIndex; // 0: Kebun, 1: Buku Panen

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
  }

  Future<void> _openSeedPicker(int plotIndex) async {
    final selectedPlant = await showModalBottomSheet<GardenPlant>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Pilih Benih Sayur & Buah', style: ChildTypography.sectionTitle),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Tanam, siram, dan panen untuk mengetahui manfaat gizinya!',
                style: ChildTypography.caption,
              ),
              const SizedBox(height: AppSpacing.md),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: ChildGardenCatalog.plants.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.1,
                  ),
                  itemBuilder: (_, i) {
                    final plant = ChildGardenCatalog.plants[i];
                    return Material(
                      color: ChildColors.gardenBg,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(ctx).pop(plant),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Text(
                                plant.emoji,
                                style: const TextStyle(fontSize: 28),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      plant.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: ChildTypography.cardTitle.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      plant.category,
                                      style: ChildTypography.caption.copyWith(
                                        fontSize: 11,
                                        color: ChildColors.gardenGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selectedPlant != null && mounted) {
      await ref.read(childEducationProvider).plantSeed(plotIndex, selectedPlant.id);
    }
  }

  Future<void> _openHarvestSheet(int plotIndex, GardenPlant plant) async {
    int? pickedOption;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final hasAnswered = pickedOption != null;
          final isCorrect = pickedOption == plant.quizCorrectIndex;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(plant.emoji, style: const TextStyle(fontSize: 44)),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Panen ${plant.name}! 🎉',
                              style: ChildTypography.sectionTitle,
                            ),
                            Text(
                              plant.category,
                              style: ChildTypography.caption.copyWith(
                                color: ChildColors.gardenGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: ChildColors.gardenBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: ChildColors.gardenGreen.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kartu Fakta Gizi',
                          style: ChildTypography.cardTitle.copyWith(
                            color: ChildColors.gardenGreen,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kandungan utama: ${plant.mainNutrients}',
                          style: ChildTypography.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(plant.bodyBenefit, style: ChildTypography.body),
                        const SizedBox(height: 6),
                        Text(
                          '💡 Tips sehat: ${plant.sugarTip}',
                          style: ChildTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Kuis Panen (+10 XP Bonus)', style: ChildTypography.cardTitle),
                  const SizedBox(height: 6),
                  Text(plant.quizQuestion, style: ChildTypography.body),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < plant.quizOptions.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: hasAnswered
                            ? null
                            : () => setSheetState(() => pickedOption = i),
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          backgroundColor: pickedOption == i
                              ? (i == plant.quizCorrectIndex
                                  ? ChildColors.gardenBg
                                  : AppColors.dangerBg)
                              : ChildColors.paper,
                          side: BorderSide(
                            color: pickedOption == i
                                ? (i == plant.quizCorrectIndex
                                    ? ChildColors.gardenGreen
                                    : AppColors.dangerText)
                                : ChildColors.border,
                            width: 2,
                          ),
                        ),
                        child: Text(plant.quizOptions[i]),
                      ),
                    ),
                  ],
                  if (hasAnswered) ...[
                    const SizedBox(height: 4),
                    Text(
                      isCorrect
                          ? 'Benar sekali! +25 Bintang XP untukmu!'
                          : 'Terima kasih sudah mencoba! Kamu tetap dapat +15 Bintang XP.',
                      style: ChildTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isCorrect
                            ? ChildColors.gardenGreen
                            : ChildColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: () async {
                        await ref
                            .read(childEducationProvider)
                            .harvestPlot(plotIndex, quizCorrect: isCorrect);
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      child: const Text('Simpan ke Buku Panen'),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final edu = ref.watch(childEducationProvider);
    final harvestedCount = edu.harvestedPlantIds.length;

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        appBar: AppBar(
          title: const Text('Kebun Gizi 🌱'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.md,
                AppSpacing.pageGutter,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _TabPill(
                      label: 'Petak Kebunku',
                      selected: _tabIndex == 0,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: _TabPill(
                      label: 'Buku Panen ($harvestedCount/${ChildGardenCatalog.plants.length})',
                      selected: _tabIndex == 1,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _tabIndex == 0
                  ? _buildPlotsView(context, edu)
                  : _buildHarvestBookView(edu),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlotsView(BuildContext context, ChildEducationProvider edu) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pageGutter),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: ChildColors.gardenBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Text('🌞', style: TextStyle(fontSize: 30)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Tanam benih, siram air, dan beri sinar matahari untuk memanen fakta gizinya!',
                  style: ChildTypography.body,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < edu.plots.length; i++) ...[
          _GardenPlotCard(
            plot: edu.plots[i],
            onPlant: () => _openSeedPicker(i),
            onWater: () => ref.read(childEducationProvider).waterPlot(i),
            onSunlight: () => ref.read(childEducationProvider).giveSunlight(i),
            onHarvest: (plant) => _openHarvestSheet(i, plant),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildHarvestBookView(ChildEducationProvider edu) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.pageGutter),
      itemCount: ChildGardenCatalog.plants.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, index) {
        final plant = ChildGardenCatalog.plants[index];
        final unlocked = edu.harvestedPlantIds.contains(plant.id);
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: unlocked ? ChildColors.paper : ChildColors.cream,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: unlocked ? ChildColors.gardenGreen : ChildColors.border,
              width: 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: unlocked ? ChildColors.gardenBg : ChildColors.border,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  unlocked ? plant.emoji : '❓',
                  style: const TextStyle(fontSize: 28),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unlocked ? plant.name : 'Tanaman Tersembunyi',
                      style: ChildTypography.cardTitle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      unlocked
                          ? 'Gizi: ${plant.mainNutrients}\n${plant.bodyBenefit}'
                          : 'Tanam dan panen ${plant.category.toLowerCase()} di kebun untuk membuka kartu gizinya.',
                      style: ChildTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ChildColors.tangerine : ChildColors.paper,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? ChildColors.tangerineDark : ChildColors.border,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: ChildColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _GardenPlotCard extends StatelessWidget {
  final GardenPlotState plot;
  final VoidCallback onPlant;
  final VoidCallback onWater;
  final VoidCallback onSunlight;
  final ValueChanged<GardenPlant> onHarvest;

  const _GardenPlotCard({
    required this.plot,
    required this.onPlant,
    required this.onWater,
    required this.onSunlight,
    required this.onHarvest,
  });

  @override
  Widget build(BuildContext context) {
    final plant = ChildGardenCatalog.byId(plot.plantId);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    String stageVisual = '🟫';
    String stageLabel = 'Petak ${plot.plotIndex + 1} masih kosong';
    if (plant != null) {
      if (plot.stage == 1) {
        stageVisual = '🌱';
        stageLabel = '${plant.name} · Tahap 1/3: Benih baru ditanam';
      } else if (plot.stage == 2) {
        stageVisual = '🌿';
        stageLabel = '${plant.name} · Tahap 2/3: Sudah disiram, butuh matahari!';
      } else {
        stageVisual = plant.emoji;
        stageLabel = '${plant.name} · Tahap 3/3: Siap dipanen!';
      }
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: ChildColors.paper,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        border: Border.all(color: ChildColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnimatedScale(
                scale: plot.stage >= 3 ? 1.08 : 1.0,
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                child: Container(
                  width: 58,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ChildColors.gardenBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(stageVisual, style: const TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant?.name ?? 'Petak ${plot.plotIndex + 1}',
                      style: ChildTypography.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(stageLabel, style: ChildTypography.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (plant == null)
            FilledButton.icon(
              onPressed: onPlant,
              icon: const Icon(Icons.eco_outlined),
              label: const Text('Tanam Benih'),
            )
          else if (plot.stage == 1)
            FilledButton.icon(
              onPressed: onWater,
              style: FilledButton.styleFrom(
                backgroundColor: ChildColors.skyWater,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.water_drop_outlined),
              label: const Text('Siram Air'),
            )
          else if (plot.stage == 2)
            FilledButton.icon(
              onPressed: onSunlight,
              style: FilledButton.styleFrom(
                backgroundColor: ChildColors.honey,
                foregroundColor: ChildColors.ink,
              ),
              icon: const Icon(Icons.wb_sunny_outlined),
              label: const Text('Sinar Matahari'),
            )
          else
            FilledButton.icon(
              onPressed: () => onHarvest(plant),
              style: FilledButton.styleFrom(
                backgroundColor: ChildColors.gardenGreen,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.celebration_outlined),
              label: const Text('Panen!'),
            ),
        ],
      ),
    );
  }
}
