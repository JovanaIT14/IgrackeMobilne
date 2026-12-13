import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class UserProvider extends ChangeNotifier {
  UserProvider(this._authService);

  final AuthService _authService;
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  int get customerCount => _authService.customerCount;
  bool get isAdmin => _currentUser?.role == UserRole.admin;

  List<UserModel> get customers => isAdmin ? _authService.customers : const [];

  bool login(String email, String password) {
    final user = _authService.login(email, password);
    if (user == null) return false;

    _currentUser = user;
    notifyListeners();
    return true;
  }

  bool register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    final user = _authService.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    if (user == null) return false;

    _currentUser = user;
    notifyListeners();
    return true;
  }

  void logout() {
    if (_currentUser == null) return;
    _currentUser = null;
    notifyListeners();
  }
}
