import 'package:mobile_clinic/models/user_model.dart';
import 'package:mobile_clinic/services/hive_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';

  static Future<bool> login(String email, String password) async {
    final user = await HiveService.login(email, password);
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString(_keyUserId, user.id);
      return true;
    }
    return false;
  }

  static Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    final existingUser = await HiveService.getUserByEmail(email);
    if (existingUser != null) {
      return false;
    }

    final user = await HiveService.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
      role: role,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setString(_keyUserId, user.id);
    return true;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    await prefs.remove(_keyUserId);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  static Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyLoggedIn) == true) {
      return prefs.getString(_keyUserId);
    }
    return null;
  }

  static Future<UserModel?> getCurrentUser() async {
    final userId = await getCurrentUserId();
    if (userId != null) {
      return HiveService.userBox.get(userId);
    }
    return null;
  }
}

