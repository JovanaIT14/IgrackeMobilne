final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Unesite email adresu.';
  if (!_emailPattern.hasMatch(email)) return 'Email adresa nije ispravna.';
  return null;
}
