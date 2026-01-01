
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool isLoading = false;

  Stream<User?> authStateChanges() {
    return _authService.authStateChanges();
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    notifyListeners();

    final result = await _authService.login(email, password);

    isLoading = false;
    notifyListeners();
    return result;
  }

  Future<bool> signup(String email, String password) async {
    isLoading = true;
    notifyListeners();

    final result = await _authService.signup(email, password);

    isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    await _authService.logout();
    notifyListeners();
  }

  User? get currentUser => _authService.currentUser;
}