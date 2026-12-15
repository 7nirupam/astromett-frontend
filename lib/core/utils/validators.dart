/// Shared form validators for authentication, onboarding, wallet, and profile.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{10,15}$');

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    final sanitized = value.replaceAll(RegExp(r'[\s-]'), '');
    if (!_phoneRegex.hasMatch(sanitized)) {
      return 'Enter a valid 10–15 digit mobile number';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'[0-9]').hasMatch(value)) {
      return 'Include at least 1 uppercase letter and 1 number';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != original) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? amount(String? value, {double min = 1, double max = 500000}) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter an amount';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'Enter a valid numeric amount';
    }
    if (parsed < min) {
      return 'Minimum amount is ₹${min.toStringAsFixed(0)}';
    }
    if (parsed > max) {
      return 'Maximum amount is ₹${max.toStringAsFixed(0)}';
    }
    return null;
  }

  static String? birthTime(String? value, {required bool isUnknown}) {
    if (isUnknown) return null;
    if (value == null || value.trim().isEmpty) {
      return 'Enter birth time or select "I don\'t know"';
    }
    final trimmed = value.trim();
    final timePattern = RegExp(
      r'^([01]?[0-9]|2[0-3]):[0-5][0-9](\s?(AM|PM|am|pm))?$',
    );
    if (!timePattern.hasMatch(trimmed)) {
      return 'Use HH:MM or HH:MM AM/PM (e.g. 06:45 AM)';
    }
    return null;
  }

  static String? placeOfBirth(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Birth place is required for planetary chart calculation';
    }
    if (value.trim().length < 2) {
      return 'Enter a valid city or place of birth';
    }
    return null;
  }
}
