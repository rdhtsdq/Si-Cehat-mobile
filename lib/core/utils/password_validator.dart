/// Validation rules for account registration passwords.
///
/// Requires at least 6 characters containing a combination of at least one
/// numeric digit (0-9) and at least one symbol (non-alphanumeric,
/// non-whitespace character).
class PasswordRequirements {
  final bool hasMinLength;
  final bool hasDigit;
  final bool hasSymbol;

  const PasswordRequirements({
    required this.hasMinLength,
    required this.hasDigit,
    required this.hasSymbol,
  });

  bool get isValid => hasMinLength && hasDigit && hasSymbol;
}

class PasswordValidator {
  const PasswordValidator._();

  static const int minLength = 6;

  static final RegExp _digitRegex = RegExp(r'[0-9]');
  static final RegExp _symbolRegex = RegExp(r'[^a-zA-Z0-9\s]');

  /// Evaluates each password requirement on the trimmed password value.
  static PasswordRequirements evaluate(String password) {
    final value = password.trim();
    return PasswordRequirements(
      hasMinLength: value.length >= minLength,
      hasDigit: _digitRegex.hasMatch(value),
      hasSymbol: _symbolRegex.hasMatch(value),
    );
  }

  /// Returns an actionable Indonesian error message if invalid, or `null`
  /// when all requirements are satisfied.
  static String? validate(String password) {
    final value = password.trim();
    if (value.isEmpty) {
      return 'Password wajib diisi';
    }

    final req = evaluate(value);
    if (req.isValid) return null;

    final contentMissing = <String>[];
    if (!req.hasDigit) contentMissing.add('angka (0-9)');
    if (!req.hasSymbol) contentMissing.add('simbol (!@#\$% dll.)');

    if (!req.hasMinLength && contentMissing.isEmpty) {
      return 'Password minimal $minLength karakter';
    }

    final contentText = contentMissing.join(' dan ');
    if (!req.hasMinLength) {
      return 'Password harus minimal $minLength karakter dan mengandung $contentText';
    }

    return 'Password harus mengandung $contentText';
  }
}
