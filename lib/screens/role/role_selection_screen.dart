import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/child_assets.dart';
import '../../core/constants/typography.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../core/widgets/app_brand_icon.dart';
import '../../data/models/child_model.dart';
import '../../providers/app_providers.dart';
import '../auth/login_screen.dart';
import '../child/child_shell_screen.dart';
import '../child/widgets/child_adventure_cards.dart';
import '../shell/main_shell_screen.dart';

class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  Future<void> _enterChildMode(BuildContext context, WidgetRef ref) async {
    await ref.read(appModeProvider).setMode(AppMode.child);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ChildShellScreen()),
    );
  }

  Future<void> _enterParentMode(BuildContext context, WidgetRef ref) async {
    await ref.read(appModeProvider).setMode(AppMode.parent);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authProvider).logout();
    ref.read(profileProvider).clearSession();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final childrenList = profile.children;
    final activeChild = profile.activeChild;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Soft ambient backdrop bridging Warm Orange (Child) & Calm Sage (Parent)
          Positioned(
            top: -70,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ChildColors.softOrange.withValues(alpha: 0.75),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primarySoft.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageGutter,
                  AppSpacing.lg,
                  AppSpacing.pageGutter,
                  AppSpacing.xl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildBrandHeader(),
                      if (childrenList.length > 1) ...[
                        const SizedBox(height: AppSpacing.md),
                        _ActiveChildSelectorCard(
                          childrenList: childrenList,
                          activeChild: activeChild,
                          onSelect: profile.selectActiveChild,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      _RoleModeCard(
                        badge: 'MAIN & BELAJAR',
                        title: 'Mode Anak',
                        subtitle: activeChild != null
                            ? 'Petualangan Sehat bersama ${activeChild.name}'
                            : 'Petualangan Sehat, Kebun Gizi & Cerita',
                        ctaLabel: 'Masuk Mode Anak',
                        assetPath: ChildAssets.heroKid,
                        fallbackEmoji: '🧒',
                        surfaceColor: ChildColors.paper,
                        artworkBg: ChildColors.softOrange,
                        accentColor: ChildColors.primary,
                        borderColor: ChildColors.tangerine,
                        chipBg: ChildColors.softOrange,
                        chipFg: ChildColors.primaryDeep,
                        shadowColor: const Color(0x1EC44D12),
                        highlights: const [
                          '🌱 Kebun Gizi',
                          '📖 Buku Cerita',
                          '⭐ Misi Harian',
                        ],
                        onTap: () => _enterChildMode(context, ref),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _RoleModeCard(
                        badge: 'PANTAU & KONSULTASI',
                        title: 'Mode Orang Tua',
                        subtitle:
                            'Pantau gizi, tumbuh kembang, skrining & konsultasi',
                        ctaLabel: 'Masuk Mode Orang Tua',
                        assetPath: ChildAssets.roleParent,
                        fallbackEmoji: '👨‍👩‍👧',
                        surfaceColor: AppColors.surface,
                        artworkBg: AppColors.primarySoft,
                        accentColor: AppColors.primary,
                        borderColor: AppColors.primary.withValues(alpha: 0.55),
                        chipBg: AppColors.primarySoft,
                        chipFg: AppColors.primary,
                        shadowColor: const Color(0x1A4A6E54),
                        highlights: const [
                          '🩺 Skrining',
                          '🥗 Rencana Menu',
                          '📈 Tracker',
                        ],
                        onTap: () => _enterParentMode(context, ref),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => _logout(context, ref),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: const Text(
                            'Keluar Akun',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x121D2B29),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const AppBrandIcon(size: 54),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'SI CEHAT',
            style: AppTypography.overline.copyWith(
              color: AppColors.primary,
              letterSpacing: 1.4,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Mau masuk sebagai siapa?',
          textAlign: TextAlign.center,
          style: AppTypography.display,
        ),
        const SizedBox(height: 6),
        Text(
          'Pilih Mode Anak untuk bermain & belajar sehat, atau Mode Orang Tua untuk memantau tumbuh kembang.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySecondary,
        ),
      ],
    );
  }
}

class _ActiveChildSelectorCard extends StatelessWidget {
  final List<ChildModel> childrenList;
  final ChildModel? activeChild;
  final ValueChanged<dynamic> onSelect;

  const _ActiveChildSelectorCard({
    required this.childrenList,
    required this.activeChild,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Profil Anak Aktif',
            textAlign: TextAlign.center,
            style: AppTypography.formLabel,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: childrenList.map((child) {
              final selected =
                  activeChild?.id.toString() == child.id.toString();
              return Semantics(
                button: true,
                selected: selected,
                label: child.name,
                excludeSemantics: true,
                child: Material(
                  color: selected ? ChildColors.honey : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => onSelect(child.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected
                              ? ChildColors.tangerineDark
                              : AppColors.border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: ChildColors.primaryDeep,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              child.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: selected
                                    ? ChildColors.ink
                                    : AppColors.text,
                              ),
                            ),
                          ),
                        ],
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
}

class _RoleModeCard extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String assetPath;
  final String fallbackEmoji;
  final Color surfaceColor;
  final Color artworkBg;
  final Color accentColor;
  final Color borderColor;
  final Color chipBg;
  final Color chipFg;
  final Color shadowColor;
  final List<String> highlights;
  final VoidCallback onTap;

  const _RoleModeCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.assetPath,
    required this.fallbackEmoji,
    required this.surfaceColor,
    required this.artworkBg,
    required this.accentColor,
    required this.borderColor,
    required this.chipBg,
    required this.chipFg,
    required this.shadowColor,
    required this.highlights,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
              border: Border.all(color: borderColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ChildIllustrationBox(
                      assetPath: assetPath,
                      fallbackEmoji: fallbackEmoji,
                      bg: artworkBg,
                      width: 88,
                      height: 88,
                      radius: 20,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              badge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            style: ChildTypography.sectionTitle.copyWith(
                              fontSize: 19,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: AppTypography.bodySecondary,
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
                  children: highlights
                      .map(
                        (item) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: chipBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: chipFg,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor,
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
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: Colors.white,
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
