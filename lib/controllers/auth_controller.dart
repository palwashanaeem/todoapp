
// controllers/auth_controller.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SecureStorageService _secureStorage = SecureStorageService();

  bool isLoading = false;
  UserModel? _userData;

  UserModel? get userData => _userData;

  Stream<User?> authStateChanges() {
    return _authService.authStateChanges();
  }

  Future<void> loadUserData() async {
    if (isLoading) return;

    try {
      _userData = await _authService.getUserData();

      if (_userData != null) {
        // 🔐 Save minimal secure snapshot
        await _secureStorage.saveUser(
          userId: _userData!.uid,
          email: _userData!.email ?? '',
        );
      } else {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } catch (e) {
      debugPrint("Error loading user data: $e");
    }

    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    notifyListeners();

    final result = await _authService.login(email, password);

    if (result) {
      await loadUserData();
    }

    isLoading = false;
    notifyListeners();
    return result;
  }

  Future<bool> signup(String email, String password) async {
    isLoading = true;
    notifyListeners();

    final result = await _authService.signup(email, password);

    if (result) {
      await loadUserData();
    }

    isLoading = false;
    notifyListeners();
    return result;
  }

  // 📱 Phone verification
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
    required Function() onAutoVerified,
  }) async {
    try {
      await _authService.verifyPhoneNumber(
        phoneNumber,
        onCodeSent,
        onError,
        onAutoVerified,
      );
    } catch (e) {
      onError(e.toString());
    }
  }

  Future<bool> verifyOTP(String verificationId, String otp) async {
    try {
      final result = await _authService.verifyOTP(verificationId, otp);

      if (result) {
        await loadUserData();
      }

      return result;
    } catch (e) {
      debugPrint("Error verifying OTP: $e");
      return false;
    }
  }

  Future<bool> completeProfile(String name, String? email) async {
    isLoading = true;
    notifyListeners();

    final result = await _authService.completeProfile(name, email);

    if (result) {
      if (_userData != null) {
        _userData = UserModel(
          uid: _userData!.uid,
          email: email ?? _userData!.email,
          name: name,
          phoneNumber: _userData!.phoneNumber,
          createdAt: _userData!.createdAt,
          isProfileComplete: true,
        );
      } else {
        await loadUserData();
      }
    }

    isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    await _authService.logout();
    await _secureStorage.clear(); // 🔐 clear secure storage
    _userData = null;
    notifyListeners();
  }

  User? get currentUser => _authService.currentUser;
}
