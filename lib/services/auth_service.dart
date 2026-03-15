import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _api.post('/user/login', data: {
      'email': email,
      'password': password,
    });

    final data = response.data;
    if (data['success'] == true) {
      final token = data['token'];
      _api.setToken(token);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('email', data['user']['email'] ?? '');
      await prefs.setString('username', data['user']['username'] ?? '');
      await prefs.setString('role', data['user']['role'] ?? '');
      await prefs.setString('department', data['user']['department'] ?? '');

      return data;
    }
    throw Exception(data['message'] ?? 'Login gagal');
  }

  Future<void> logout() async {
    _api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<UserModel?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return null;

    _api.setToken(token);
    return UserModel(
      email: prefs.getString('email') ?? '',
      username: prefs.getString('username') ?? '',
      role: prefs.getString('role') ?? '',
      department: prefs.getString('department') ?? '',
    );
  }

  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
    required String department,
  }) async {
    final response = await _api.post('/user/register', data: {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
      'role': role,
      'department': department,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> changePassword(
      String oldPassword, String newPassword) async {
    final response = await _api.put('/user/change-password', data: {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> resetPassword(
      String email, String newPassword) async {
    final response = await _api.put('/user/reset-password/$email', data: {
      'newPassword': newPassword,
    });
    return response.data;
  }
}
