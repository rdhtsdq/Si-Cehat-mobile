import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/typography.dart';
import '../../../core/theme/app_tokens.dart';

/// Core menu tile on Beranda.
class HomeMenuTile extends StatelessWidget {
  final IconData icon;
  final String? assetPath;
  final String label;
  final Color tint;
  final Color iconColor;
  final VoidCallback onTap;

  const HomeMenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.assetPath,
    this.tint = AppColors.primarySoft,
    this.iconColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final hasAsset = assetPath != null && assetPath!.isNotEmpty;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 108),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.card,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: hasAsset ? 56 : AppSizes.iconTile,
                  height: hasAsset ? 56 : AppSizes.iconTile,
                  padding: hasAsset ? const EdgeInsets.all(4) : EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: hasAsset
                      ? Image.asset(
                          assetPath!,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (_, _, _) =>
                              Icon(icon, size: 24, color: iconColor),
                        )
                      : Icon(icon, size: 24, color: iconColor),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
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
