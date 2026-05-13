// lib/core/utils/email_validator.dart
final _emailRegex = RegExp(
  r"^(?=.{6,254}$)(?!.*\.\.)[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$",
);

// Tiny sample blocklist. Replace/extend with your own or fetch remotely.
const Set<String> _disposableDomains = {
  'mailinator.com',
  'tempmail.com',
  '10minutemail.com',
  'guerrillamail.com',
  'yopmail.com',
  'trashmail.com',
  'sharklasers.com',
  'getnada.com',
  'fakeinbox.com',
};

bool isValidEmailFormat(String email) => _emailRegex.hasMatch(email);

bool isDisposableDomain(String email) {
  final at = email.lastIndexOf('@');
  if (at <= 0 || at == email.length - 1) return true;
  final domain = email.substring(at + 1).toLowerCase();
  return _disposableDomains.contains(domain);
}

/// Use this in your form before calling sign-up.
String? validateEmailForSignUp(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Email is required';
  if (!isValidEmailFormat(email)) return 'Enter a valid email address';
  if (isDisposableDomain(email)) return 'Disposable email domains are not allowed';
  return null;
}
