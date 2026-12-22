/// Shared by registration and password change. Existing accounts may sign in
/// using their existing credentials. Firebase's server policy must also be set.
class PasswordPolicy {
  static const minLength = 10;
  static const maxLength = 4096;

  static Map<String, bool> requirements(String value) => {
    'At least $minLength characters': value.length >= minLength,
    'One uppercase letter (A–Z)': RegExp(r'[A-Z]').hasMatch(value),
    'One lowercase letter (a–z)': RegExp(r'[a-z]').hasMatch(value),
    'One number (0–9)': RegExp(r'[0-9]').hasMatch(value),
    'One special character (e.g. ! @ #)': RegExp(r'''[\^$*.\[\]{}()?"!@#%&/\\,><':;|_~`-]''').hasMatch(value),
  };

  static String? validate(String? value) {
    final password = value ?? '';
    if (password.length > maxLength) return 'Password is too long.';
    if (!requirements(password).values.every((met) => met)) {
      return 'Meet all five password requirements below.';
    }
    return null;
  }

  static String? email(String? value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value?.trim() ?? '')
          ? null : 'Enter a valid email';
}
