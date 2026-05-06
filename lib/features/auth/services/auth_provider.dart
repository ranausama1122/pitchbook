import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

enum AuthStatus {
  checking,
  authenticated,
  unauthenticated,
}

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.checking;
  UserModel? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  // FIX: Read role directly from _currentUser
  // Never guess — always read from the fetched Firestore document
  bool get isOwner => _currentUser?.role == 'owner';
  bool get isPlayer => _currentUser?.role == 'player';

  AuthProvider() {
    checkSession();
  }

  // ─────────────────────────────────────────
  // CHECK SESSION ON APP OPEN
  // ─────────────────────────────────────────
  Future<void> checkSession() async {
    // Always start as checking
    _status = AuthStatus.checking;
    _currentUser = null;
    notifyListeners();

    try {
      // FIX: Wait for Firestore fetch to fully complete
      final UserModel? user = await _authService.checkCurrentSession();

      if (user != null) {
        _currentUser = user;
        _status = AuthStatus.authenticated;
        debugPrint('✅ Session restored: ${user.email} | role: ${user.role}');
      } else {
        _status = AuthStatus.unauthenticated;
        debugPrint('ℹ️ No active session');
      }
    } catch (e) {
      debugPrint('❌ Session check error: $e');
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  // ─────────────────────────────────────────
  // SIGN UP
  // ─────────────────────────────────────────
  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final AuthResult result = await _authService.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );

      if (result.success && result.user != null) {
        _currentUser = result.user;
        _status = AuthStatus.authenticated;
        debugPrint('✅ Signed up: ${result.user!.email} | role: ${result.user!.role}');
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.errorMessage;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Unexpected error. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  // ─────────────────────────────────────────
  // LOGIN
  // FIX: Await Firestore fetch fully before setting state
  // ─────────────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final AuthResult result = await _authService.login(
        email: email,
        password: password,
      );

      if (result.success && result.user != null) {
        _currentUser = result.user;
        _status = AuthStatus.authenticated;
        debugPrint('✅ Logged in: ${result.user!.email} | role: ${result.user!.role}');
        _setLoading(false);
        // FIX: notify AFTER setting both user and status
        notifyListeners();
        return true;
      } else {
        _errorMessage = result.errorMessage;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Unexpected error. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  // ─────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────
  Future<void> logout() async {
    _status = AuthStatus.checking;
    notifyListeners();

    await _authService.logout();

    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    debugPrint('ℹ️ Logged out');
  }

  // ─────────────────────────────────────────
  // FORGOT PASSWORD
  // ─────────────────────────────────────────
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _clearError();

    final AuthResult result =
    await _authService.sendPasswordReset(email);

    _setLoading(false);
    if (!result.success) {
      _errorMessage = result.errorMessage;
    }
    return result.success;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}