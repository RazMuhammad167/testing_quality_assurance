/// Utility functions for input validation
class ValidationUtils {
  ValidationUtils._();

  static bool isValidEmail(String email) {
    if (email.isEmpty) return false;
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    if (!isValidEmail(value)) return 'Enter a valid email address';
    return null;
  }

  static bool isValidPassword(String password) => password.length >= 8;

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (!isValidPassword(value)) return 'Password must be at least 8 characters';
    return null;
  }

  static bool isValidUrl(String url) {
    if (url.isEmpty) return false;
    final uri = Uri.tryParse(url);
    return uri != null && uri.hasScheme && uri.hasAuthority;
  }

  static bool isValidPhone(String phone) {
    if (phone.isEmpty) return false;
    final cleaned = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    return RegExp(r'^\+?[0-9]{7,15}$').hasMatch(cleaned);
  }

  static bool isNotEmpty(String? value) =>
      value != null && value.trim().isNotEmpty;

  static bool isInRange(num value, num min, num max) =>
      value >= min && value <= max;

  static bool isPositive(num value) => value > 0;

  static bool isNonNegative(num value) => value >= 0;

  static String? validateRequired(String? value,
      {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }
}
