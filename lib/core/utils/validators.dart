abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _phoneAllowedRegex = RegExp(r'^[0-9+\-\s()]{7,20}$');

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Name is required.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validateContact(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Contact number is required.';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    if (!_phoneAllowedRegex.hasMatch(trimmed) || digitsOnly.length < 7) {
      return 'Enter a valid contact number.';
    }
    return null;
  }

  static String? validateDescription(
    String? value, {
    int maxLength = 5000,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Bug description is required.';
    }
    if (trimmed.length > maxLength) {
      return 'Description cannot exceed $maxLength characters.';
    }
    return null;
  }
}
