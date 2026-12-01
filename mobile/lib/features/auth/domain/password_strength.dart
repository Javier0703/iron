/// Email validation & 4-level password strength assessment aligned with `login_register.html`.
abstract final class AuthValidators {
  static final RegExp _emailRx = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _upperRx = RegExp(r'[A-Z]');
  static final RegExp _digitRx = RegExp(r'[0-9]');
  static final RegExp _specialRx = RegExp(r'[^A-Za-z0-9]');

  static bool isValidEmail(String raw) => _emailRx.hasMatch(raw.trim());

  static PasswordStrengthAssessment assessPassword(String password) {
    final hasMinLength = password.length >= 8;
    final hasUppercase = _upperRx.hasMatch(password);
    final hasNumber = _digitRx.hasMatch(password);
    final hasSpecial = _specialRx.hasMatch(password);

    var level = 0;
    if (password.isNotEmpty) {
      if (hasMinLength) level++;
      if (hasUppercase) level++;
      if (hasNumber) level++;
      if (hasSpecial && password.length >= 10) level++;
      if (level == 0) {
        level = 1;
      }
    }

    final label = switch (level) {
      1 => 'Débil',
      2 => 'Media',
      3 => 'Buena',
      4 => 'Fuerte',
      _ => '',
    };

    return PasswordStrengthAssessment(
      hasMinLength: hasMinLength,
      hasUppercase: hasUppercase,
      hasNumber: hasNumber,
      hasSpecial: hasSpecial,
      level: level,
      label: label,
    );
  }
}

/// Result of live password strength evaluation (levels `0..4`).
final class PasswordStrengthAssessment {
  const PasswordStrengthAssessment({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasNumber,
    required this.hasSpecial,
    required this.level,
    required this.label,
  });

  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasNumber;
  final bool hasSpecial;
  final int level;
  final String label;

  bool get isValidForRegistration =>
      hasMinLength && hasUppercase && hasNumber;
}
