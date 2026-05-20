import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinergi_flutter/features/auth/data/services/auth_service.dart';
import 'dart:io';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _userRole;
  String? get userRole => _userRole;

  // Fungsi Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();
    notifyListeners();

    try {
      final response = await _authService.signIn(email, password);

      final token = response['token'];

      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);

        if (response['user'] != null && response['user']['role'] != null) {
          _userRole = response['user']['role'].toString().toLowerCase();
          await prefs.setString('user_role', _userRole!);
        }

        _setLoading(false);
        return true;
      } else {
        _errorMessage = 'Token tidak ditemukan dari server';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> checkLoginStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');

    _userRole = prefs.getString('user_role');

    return token != null;
  }

  Future<bool> register({
    required String fullName,
    required String username,
    required String personalNumber,
    required String email,
    required String password,
    required File photo,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final isSuccess = await _authService.register(
        fullName: fullName,
        username: username,
        personalNumber: personalNumber,
        email: email,
        password: password,
        photo: photo,
      );

      _isLoading = false;
      notifyListeners();
      return isSuccess;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final isSuccess = await _authService.verifyOtp(email, otp);
      _isLoading = false;
      notifyListeners();
      return isSuccess;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resendOtp(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final isSuccess = await _authService.resendRegistrationOtp(email);
      _isLoading = false;
      notifyListeners();
      return isSuccess;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendForgotPasswordOtp(
    String identifier,
    String newPassword,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final isSuccess = await _authService.sendPasswordResetOtp(
        identifier,
        newPassword,
      );
      _isLoading = false;
      notifyListeners();
      return isSuccess;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyForgotPasswordOtp(String email, String otp) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final isSuccess = await _authService.verifyOtpForgetPassword(email, otp);
      _isLoading = false;
      notifyListeners();
      return isSuccess;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resendForgotPasswordOtp(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final isSuccess = await _authService.resendOtpForgetPassword(email);
      _isLoading = false;
      notifyListeners();
      return isSuccess;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String? token = prefs.getString('auth_token');

    if (token != null) {
      await _authService.logout(token);
    }

    await prefs.remove('auth_token');
    await prefs.remove('user_role');

    _userRole = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // TODO: Tambahkan fungsi register, verifyOtp, dll dengan pola yang sama
}
