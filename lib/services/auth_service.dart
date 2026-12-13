import '../models/user_model.dart';

class AuthService {
  final _accounts = <String, _Account>{
    'korisnik@toyland.com': _Account(
      UserModel(
        id: 'user-1',
        firstName: 'Marko',
        lastName: 'Petrović',
        email: 'korisnik@toyland.com',
        role: UserRole.customer,
      ),
      '123456',
    ),
    'admin@toyland.com': _Account(
      UserModel(
        id: 'user-2',
        firstName: 'Admin',
        lastName: 'Toyland',
        email: 'admin@toyland.com',
        role: UserRole.admin,
      ),
      'admin123',
    ),
  };

  int _nextId = 3;

  int get customerCount {
    var count = 0;
    for (final account in _accounts.values) {
      if (account.user.role == UserRole.customer) count++;
    }
    return count;
  }

  List<UserModel> get customers => [
    for (final account in _accounts.values)
      if (account.user.role == UserRole.customer) account.user,
  ];

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  bool emailExists(String email) =>
      _accounts.containsKey(_normalizeEmail(email));

  UserModel? login(String email, String password) {
    final account = _accounts[_normalizeEmail(email)];
    if (account == null || account.password != password) return null;
    return account.user;
  }

  UserModel? register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    if (emailExists(email)) return null;

    final normalizedEmail = _normalizeEmail(email);
    final user = UserModel(
      id: 'user-${_nextId++}',
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: normalizedEmail,
      role: UserRole.customer,
    );
    _accounts[normalizedEmail] = _Account(user, password);
    return user;
  }
}

class _Account {
  const _Account(this.user, this.password);

  final UserModel user;
  final String password;
}
