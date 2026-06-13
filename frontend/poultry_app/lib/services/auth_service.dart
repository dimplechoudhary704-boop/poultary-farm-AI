import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class AuthService {
  static const String _baseUrl = 'http://127.0.0.1:5000';
  static const String _tokenKey = 'auth_token';
  static const String _userFullNameKey = 'user_full_name';
  static const String _userEmailKey = 'user_email';

  static Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final token = body['token'] as String;
      final userJson = body['user'] as Map<String, dynamic>;
      await _saveToken(token);
      await _saveUserProfile(userJson);
      return User.fromJson(userJson);
    }

    final errorBody = jsonDecode(response.body) as Map<String, dynamic>;
    throw AuthException(errorBody['error'] as String? ?? 'Login failed.');
  }

  static Future<void> signup(
    String fullName,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 201) {
      final errorBody = jsonDecode(response.body) as Map<String, dynamic>;
      throw AuthException(errorBody['error'] as String? ?? 'Signup failed.');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userFullNameKey);
    await prefs.remove(_userEmailKey);
  }

  static Future<bool> hasValidToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<String?> getUserFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userFullNameKey);
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> _saveUserProfile(Map<String, dynamic> userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _userFullNameKey,
      userJson['full_name'] as String? ?? userJson['fullName'] as String? ?? '',
    );
    await prefs.setString(_userEmailKey, userJson['email'] as String);
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}
