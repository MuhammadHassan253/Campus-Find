import 'password_policy.dart';

class InputValidation {
  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < 2 || v.length > 100 || !RegExp(r'\p{L}', unicode: true).hasMatch(v)) {
      return 'Enter your full name (2–100 characters)';
    }
    return null;
  }
  static String? studentId(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < 3 || v.length > 80 || !RegExp(r'^[A-Za-z0-9][A-Za-z0-9 /._-]*$').hasMatch(v)) {
      return 'Enter a valid student ID (letters, digits, spaces, /, -, . or _)';
    }
    return null;
  }
  static String? description(String? value) {
    final v = value?.trim() ?? '';
    return v.length < 10 || v.length > 1500 ? 'Enter 10–1500 characters' : null;
  }
  /// Optional, local Pakistani mobile number or email; normalize +92 to 03...
  static String normalizedContact(String value) {
    final v = value.trim();
    if (v.contains('@')) return v;
    final n = v.replaceAll(RegExp(r'[\s()-]'), '');
    return n.startsWith('+923') ? '0${n.substring(3)}' : n;
  }
  static String? contact(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (v.length > 150) return 'Use at most 150 characters';
    if (v.contains('@')) return PasswordPolicy.email(v);
    return RegExp(r'^03[0-9]{9}$').hasMatch(normalizedContact(v))
      ? null : 'Enter an 11-digit mobile number (03…) or a valid email';
  }
}
