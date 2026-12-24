import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_text_field.dart';
import '../../providers/app_providers.dart';
import '../auth/login_screen.dart';

/// Confirmation bottom sheet for permanently deleting the active account.
///
/// Requires password verification for real accounts before calling
/// `DELETE /api/auth/account`, and clearly explains the irreversible outcome
/// with icon + text cues (never color alone).
class DeleteAccountSheet extends ConsumerStatefulWidget {
  const DeleteAccountSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheet,
      ),
      builder: (_) => const DeleteAccountSheet(),
    );
  }

  @override
  ConsumerState<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<DeleteAccountSheet> {
  final _passwordController = TextEditingController();
  String? _passwordError;
  String? _serverError;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete() async {
    if (_isSubmitting) return;

    final authProv = ref.read(authProvider);
    final isDemoMode = authProv.isDemoMode;
    final password = _passwordController.text.trim();

    if (!isDemoMode && password.isEmpty) {
      setState(() {
        _passwordError = 'Password wajib diisi untuk konfirmasi';
        _serverError = null;
      });
      return;
    }

    setState(() {
      _passwordError = null;
      _serverError = null;
      _isSubmitting = true;
    });

    final result = await authProv.deleteAccount(password: password);
    if (!mounted) return;

    if (result['success'] == true) {
      ref.read(profileProvider).clearSession();
      final messenger = ScaffoldMessenger.of(context);
      final message = result['message'] as String? ??
          'Akun Anda telah dihapus permanen.';

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } else {
      setState(() {
        _isSubmitting = false;
        _serverError = result['message'] as String? ??
            'Gagal menghapus akun. Silakan coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDemoMode = ref.watch(authProvider.select((a) => a.isDemoMode));
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      canPop: !_isSubmitting,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            bottomInset + AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hapus Akun Permanen',
                      style: AppTypography.h2.copyWith(
                        color: AppColors.dangerText,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                    ),
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Irreversible warning box (icon + border + text, not color alone)
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.riskHighBorder,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: AppColors.dangerText,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        isDemoMode
                            ? 'Anda sedang menggunakan Mode Demo. Menghapus akun akan mereset seluruh data demo lokal pada perangkat ini dan mengeluarkan Anda ke halaman masuk.'
                            : 'Tindakan ini tidak dapat dibatalkan. Seluruh data akun, profil ibu & anak, catatan pertumbuhan, serta riwayat skrining akan dihapus permanen.',
                        style: AppTypography.body.copyWith(
                          color: AppColors.dangerText,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              if (_serverError != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: AppColors.dangerText.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: AppColors.dangerText,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          _serverError!,
                          style: AppTypography.body.copyWith(
                            color: AppColors.dangerText,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              if (!isDemoMode) ...[
                AppTextField(
                  label: 'Konfirmasi Password',
                  hintText: 'Masukkan password akun Anda',
                  controller: _passwordController,
                  isPassword: true,
                  errorText: _passwordError,
                  onChanged: (_) {
                    if (_passwordError != null || _serverError != null) {
                      setState(() {
                        _passwordError = null;
                        _serverError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, AppSizes.buttonHeight),
                        side: const BorderSide(color: AppColors.border),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.button,
                        ),
                        foregroundColor: AppColors.text,
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSubmitting ? null : _handleDelete,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, AppSizes.buttonHeight),
                        backgroundColor: AppColors.dangerText,
                        foregroundColor: AppColors.onPrimary,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.button,
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.onPrimary,
                              ),
                            )
                          : const Text('Hapus Akun'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
