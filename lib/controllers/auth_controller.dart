import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;
  final SessionService _sessionService;

  User? _currentUser;

  AuthController({AuthService? authService, SessionService? sessionService})
    : _authService = authService ?? AuthService.instance,
      _sessionService = sessionService ?? SessionService.instance;

  User? get currentUser => _currentUser;

  bool get isAuthenticated => _currentUser != null;

  Future<void> restoreSession() async {
    final userId = await _sessionService.getUserId();

    if (userId != null) {
      _currentUser = await _authService.getUserById(userId);

      if (_currentUser == null) {
        await _sessionService.clearSession();
      }
    }

    notifyListeners();
  }

  Future<User> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) {
    return _authService.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
  }

  Future<void> login({required String email, required String password}) async {
    final user = await _authService.login(email: email, password: password);

    await _sessionService.saveSession(user.id!);

    _currentUser = user;

    notifyListeners();
  }

  Future<void> refreshUser() async {
    final id = _currentUser?.id;

    if (id != null) {
      _currentUser = await _authService.getUserById(id);

      if (_currentUser == null) {
        await _sessionService.clearSession();
      }

      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _sessionService.clearSession();

    _currentUser = null;

    notifyListeners();
  }
}
