import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../data/child_sugar_catalog.dart';
import '../../data/models/child_education_models.dart';
import '../../providers/app_providers.dart';

class SugarDetectiveScreen extends ConsumerStatefulWidget {
  const SugarDetectiveScreen({super.key});

  @override
  ConsumerState<SugarDetectiveScreen> createState() =>
      _SugarDetectiveScreenState();
}

class _SugarDetectiveScreenState extends ConsumerState<SugarDetectiveScreen> {
  int _index = 0;
  int? _pickedIndex;

  Future<void> _pick(int idx) async {
    final challenge = ChildSugarCatalog.challenges[_index];
    setState(() => _pickedIndex = idx);
    if (idx == challenge.healthierIndex) {
      await ref.read(childEducationProvider).solveSugarChallenge(challenge.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final edu = ref.watch(childEducationProvider);
    final challenge = ChildSugarCatalog.challenges[_index];
    final hasPicked = _pickedIndex != null;
    final isCorrect = _pickedIndex == challenge.healthierIndex;

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        appBar: AppBar(title: const Text('Detektif Gula 🔍')),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageGutter),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tantangan ${_index + 1} dari ${ChildSugarCatalog.challenges.length}',
                  style: ChildTypography.caption,
                ),
                Text(
                  '${edu.solvedSugarIds.length}/12 terpecahkan',
                  style: ChildTypography.caption.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: edu.solvedSugarIds.length /
                    ChildSugarCatalog.challenges.length,
                minHeight: 8,
                backgroundColor: ChildColors.border,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(ChildColors.tangerine),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: ChildColors.paper,
                borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
                border: Border.all(color: ChildColors.border, width: 1.5),
              ),
              child: Text(
                challenge.prompt,
                style: ChildTypography.sectionTitle,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _SugarOptionCard(
              option: challenge.optionA,
              selected: _pickedIndex == 0,
              revealSpoons: isCorrect,
              isHealthier: challenge.healthierIndex == 0,
              onTap: () => _pick(0),
            ),
            const SizedBox(height: AppSpacing.sm),
            _SugarOptionCard(
              option: challenge.optionB,
              selected: _pickedIndex == 1,
              revealSpoons: isCorrect,
              isHealthier: challenge.healthierIndex == 1,
              onTap: () => _pick(1),
            ),
            if (hasPicked) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isCorrect ? ChildColors.gardenBg : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isCorrect
                        ? ChildColors.gardenGreen
                        : ChildColors.tangerine,
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCorrect
                          ? 'Pilihan Tepat! +10 XP 🎉'
                          : 'Coba periksa lagi ya! 🔍',
                      style: ChildTypography.cardTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isCorrect
                          ? challenge.explanation
                          : 'Bandingkan bahan dan rasa manisnya—coba ketuk pilihan satunya untuk melihat takaran sendok gulanya!',
                      style: ChildTypography.body,
                    ),
                  ],
                ),
              ),
              if (isCorrect) ...[
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _index =
                          (_index + 1) % ChildSugarCatalog.challenges.length;
                      _pickedIndex = null;
                    });
                  },
                  child: const Text('Tantangan Berikutnya'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SugarOptionCard extends StatelessWidget {
  final SugarOption option;
  final bool selected;
  final bool revealSpoons;
  final bool isHealthier;
  final VoidCallback onTap;

  const _SugarOptionCard({
    required this.option,
    required this.selected,
    required this.revealSpoons,
    required this.isHealthier,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? (isHealthier ? ChildColors.gardenGreen : ChildColors.tangerine)
        : ChildColors.border;

    return Material(
      color: selected
          ? (isHealthier ? ChildColors.gardenBg : AppColors.primarySoft)
          : ChildColors.paper,
      borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
            border: Border.all(color: borderColor, width: selected ? 2.5 : 1.5),
          ),
          child: Row(
            children: [
              Text(option.emoji, style: const TextStyle(fontSize: 38)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.label, style: ChildTypography.cardTitle),
                    if (revealSpoons) ...[
                      const SizedBox(height: 4),
                      Text(
                        option.detail,
                        style: ChildTypography.caption.copyWith(
                          color: isHealthier
                              ? ChildColors.gardenGreen
                              : AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option.sugarSpoons == 0
                            ? '✨ 0 sendok teh gula'
                            : '🥄 ' * option.sugarSpoons.ceil().clamp(1, 8),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
