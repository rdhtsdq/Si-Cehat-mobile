import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/constants/typography.dart';
import '../../../providers/app_providers.dart';

/// Protects transitions from Child Mode back to Parent Mode.
///
/// Uses a 4-digit PIN when configured, or an adult multiplication challenge
/// when no PIN is set. Includes a "Lupa PIN?" escape hatch so parents are
/// never locked out.
class ParentGateSheet extends ConsumerStatefulWidget {
  final MathChallenge? challengeOverride;

  const ParentGateSheet({super.key, this.challengeOverride});

  static Future<bool> show(
    BuildContext context, {
    MathChallenge? challengeOverride,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ParentGateSheet(challengeOverride: challengeOverride),
    );
    return result == true;
  }

  @override
  ConsumerState<ParentGateSheet> createState() => _ParentGateSheetState();
}

class _ParentGateSheetState extends ConsumerState<ParentGateSheet> {
  final _inputController = TextEditingController();
  late MathChallenge _challenge;
  bool _recoveryMode = false;
  bool _isChecking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _challenge = widget.challengeOverride ??
        ref.read(appModeProvider).generateMathChallenge();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final modeProv = ref.read(appModeProvider);
    final authProv = ref.read(authProvider);
    final text = _inputController.text.trim();

    if (text.isEmpty) {
      setState(() => _error = 'Isi jawaban terlebih dahulu.');
      return;
    }

    if (modeProv.hasPin && !_recoveryMode) {
      final valid = await modeProv.verifyPin(text);
      if (!mounted) return;
      if (valid) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _error = 'PIN belum cocok. Coba lagi.');
      }
      return;
    }

    if (_recoveryMode && !authProv.isDemoMode && (authProv.currentUserEmail ?? '').isNotEmpty) {
      setState(() {
        _isChecking = true;
        _error = null;
      });
      final res = await authProv.login(
        identifier: authProv.currentUserEmail!,
        password: text,
      );
      if (!mounted) return;
      setState(() => _isChecking = false);
      if (res['success'] == true) {
        await modeProv.clearPin();
        if (mounted) Navigator.of(context).pop(true);
      } else {
        setState(() => _error = 'Password akun tidak cocok.');
      }
      return;
    }

    // Math challenge (default when no PIN, or demo-mode recovery)
    if (_challenge.checkAnswer(text)) {
      if (_recoveryMode) {
        await modeProv.clearPin();
      }
      if (mounted) Navigator.of(context).pop(true);
    } else {
      setState(() => _error = 'Jawaban belum tepat, coba hitung lagi ya.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final modeProv = ref.watch(appModeProvider);
    final authProv = ref.watch(authProvider);
    final usePin = modeProv.hasPin && !_recoveryMode;
    final usePasswordRecovery = _recoveryMode &&
        !authProv.isDemoMode &&
        (authProv.currentUserEmail ?? '').isNotEmpty;

    final title = usePin
        ? 'Masukkan PIN Orang Tua'
        : (_recoveryMode ? 'Reset PIN Orang Tua' : 'Verifikasi Orang Tua');

    final subtitle = usePin
        ? 'Masukkan 4 digit PIN untuk masuk ke Mode Orang Tua.'
        : (usePasswordRecovery
            ? 'Masukkan password akun (${authProv.currentUserEmail}) untuk membuka dan menghapus PIN.'
            : _challenge.question);

    final buttonText = _recoveryMode ? 'Buka & Hapus PIN' : 'Buka Mode Orang Tua';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.h2),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppTypography.caption),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _inputController,
              autofocus: true,
              obscureText: usePin || usePasswordRecovery,
              keyboardType: usePasswordRecovery
                  ? TextInputType.visiblePassword
                  : TextInputType.number,
              maxLength: usePin ? 4 : null,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: usePin
                    ? 'PIN 4 Digit'
                    : (usePasswordRecovery ? 'Password Akun' : 'Jawaban Angka'),
                hintText: usePin
                    ? '••••'
                    : (usePasswordRecovery ? 'Masukkan password' : 'Tulis angka'),
                counterText: '',
                errorText: _error,
              ),
            ),
            if (usePin) ...[
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _recoveryMode = true;
                      _inputController.clear();
                      _error = null;
                    });
                  },
                  child: const Text('Lupa PIN?'),
                ),
              ),
            ] else
              const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _isChecking ? null : _submit,
              child: _isChecking
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : Text(buttonText),
            ),
          ],
        ),
      ),
    );
  }
}
