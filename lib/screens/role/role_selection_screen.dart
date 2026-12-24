import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/typography.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../core/widgets/app_brand_icon.dart';
import '../../providers/app_mode_provider.dart';
import '../../providers/app_providers.dart';
import '../auth/login_screen.dart';
import '../child/child_shell_screen.dart';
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppBrandIcon(size: 72)),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'SI CEHAT',
                    textAlign: TextAlign.center,
                    style: AppTypography.overline.copyWith(letterSpacing: 1.4),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Mau masuk sebagai siapa?',
                    textAlign: TextAlign.center,
                    style: AppTypography.display,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Pilih Mode Anak untuk bermain & belajar sehat, atau Mode Orang Tua untuk memantau tumbuh kembang.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySecondary,
                  ),
                  if (childrenList.length > 1) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Profil Anak Aktif:',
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
                        return ChoiceChip(
                          label: Text(child.name),
                          selected: selected,
                          onSelected: (_) => profile.selectActiveChild(child.id),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  _RoleCard(
                    emoji: '🧒',
                    title: 'Mode Anak',
                    subtitle: activeChild != null
                        ? 'Petualangan Sehat bersama ${activeChild.name}'
                        : 'Petualangan Sehat, Kebun Gizi & Cerita',
                    accent: ChildColors.tangerine,
                    softBg: AppColors.primarySoft,
                    onTap: () => _enterChildMode(context, ref),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _RoleCard(
                    emoji: '👨‍👩‍👧',
                    title: 'Mode Orang Tua',
                    subtitle: 'Pantau gizi, aktivitas anak, & konsultasi',
                    accent: AppColors.primary,
                    softBg: AppColors.surface,
                    onTap: () => _enterParentMode(context, ref),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _logout(context, ref),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Keluar Akun'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color accent;
  final Color softBg;
  final VoidCallback onTap;

  const _RoleCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.softBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: softBg,
        borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
              border: Border.all(color: accent, width: 2.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 32)),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: ChildTypography.sectionTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: AppTypography.bodySecondary,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
