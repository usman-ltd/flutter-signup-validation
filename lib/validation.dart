// This local fixture is the entire simulated user database.
bool isEmailAlreadyRegistered(String email) {
  const registered = {'test@gmail.com', 'member@example.org'};
  return registered.contains(email.trim().toLowerCase());
}

String? validateName(String? value) {
  final name = (value ?? '').trim();
  if (name.isEmpty) return 'Enter your full name';
  if (name.runes.length < 3) return 'Use at least 3 characters';
  return null;
}

String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Enter your email address';

  final parts = email.split('@');
  final local = RegExp(r"^[a-zA-Z0-9!#$%&'*+/=?^_\x60{|}~.-]+$");
  final domain = RegExp(
    r'^(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}$',
  );
  if (parts.length != 2 || email.length > 254 ||
      parts.first.length > 64 || !local.hasMatch(parts.first) ||
      parts.first.startsWith('.') || parts.first.endsWith('.') ||
      parts.first.contains('..') || !domain.hasMatch(parts.last)) {
    return 'Enter a valid email address';
  }
  if (isEmailAlreadyRegistered(email)) return 'User already exists';
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.trim().isEmpty) return 'Enter a password';
  if (value.runes.length < 8) return 'Use at least 8 characters';
  return null;
}

String? validateConfirmation(String? value, String password) {
  if (value == null || value.isEmpty) return 'Confirm your password';
  if (value != password) return 'Passwords do not match';
  return null;
}
