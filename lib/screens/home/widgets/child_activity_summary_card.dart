import 'package:flutter/material.dart';
import '../../../core/constants/typography.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/calm_widgets.dart';

class ChildActivitySummaryCard extends StatelessWidget {
  final String childName;
  final int childActivityCount;
  final int waterGlasses;
  final VoidCallback onOpenChildMode;
  final VoidCallback onOpenTracker;

  const ChildActivitySummaryCard({
    super.key,
    required this.childName,
    required this.childActivityCount,
    required this.waterGlasses,
    required this.onOpenChildMode,
    required this.onOpenTracker,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.md),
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
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('🧒', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aktivitas Mode Anak ($childName)',
                      style: AppTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$childActivityCount kegiatan dicatat anak · $waterGlasses/8 gelas air hari ini',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onOpenTracker,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Lihat Riwayat'),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: FilledButton(
                  onPressed: onOpenChildMode,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Buka Mode Anak'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
