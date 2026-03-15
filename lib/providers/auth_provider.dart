import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;

  Future<void> checkAuth() async {
    _user = await _authService.getStoredUser();
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _authService.login(email, password);
      _user = UserModel.fromJson(data['user']);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Koneksi ke server gagal';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<String?> changePassword(String oldPw, String newPw) async {
    try {
      final data = await _authService.changePassword(oldPw, newPw);
      return data['success'] == true ? null : (data['message'] ?? 'Gagal');
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Gagal mengubah password';
    }
  }

  Future<String?> resetPassword(String email, String newPw) async {
    try {
      final data = await _authService.resetPassword(email, newPw);
      return data['success'] == true ? null : (data['message'] ?? 'Gagal');
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Gagal mereset password';
    }
  }

  Future<String?> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
    required String department,
  }) async {
    try {
      final data = await _authService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        role: role,
        department: department,
      );
      return data['success'] == true ? null : (data['message'] ?? 'Gagal');
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Gagal mendaftarkan user';
    }
  }
}
