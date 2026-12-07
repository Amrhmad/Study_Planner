import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Backend address for Flutter Web on Chrome.
  static const String baseUrl = 'http://localhost:3000/api';

  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      }),
    );

    final data = _handleAuthResponse(response);
    await _saveUserSession(data);

    return data;
  }

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim().toLowerCase(),
        'password': password,
      }),
    );

    final data = _handleAuthResponse(response);
    await _saveUserSession(data);

    return data;
  }

  // SAVE TOKEN AND USER DATA
  static Future<void> _saveUserSession(
    Map<String, dynamic> data,
  ) async {
    final token = data['token'];
    final user = data['user'];

    if (token == null || user == null) {
      throw Exception('Invalid server response.');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('auth_token', token.toString());
    await prefs.setString('user_name', user['name'].toString());
    await prefs.setString('user_email', user['email'].toString());

    final image = user['profileImage'];

    if (image is String && image.isNotEmpty) {
      await prefs.setString('profile_image', image);
    } else {
      await prefs.remove('profile_image');
    }
  }

  // SAVE PROFILE DATA LOCALLY AFTER SERVER SUCCESS
  static Future<void> _saveProfileUser(
    Map<String, dynamic> user,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    if (user['name'] != null) {
      await prefs.setString('user_name', user['name'].toString());
    }

    if (user['email'] != null) {
      await prefs.setString('user_email', user['email'].toString());
    }

    final image = user['profileImage'];

    if (image is String && image.isNotEmpty) {
      await prefs.setString('profile_image', image);
    } else {
      await prefs.remove('profile_image');
    }
  }

  // GET CURRENT USER PROFILE FROM BACKEND
  static Future<Map<String, dynamic>> getProfile() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please login again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final data = _handleResponse(response);
    final user = Map<String, dynamic>.from(data['user']);

    await _saveProfileUser(user);

    return user;
  }

  // UPDATE USER NAME AND/OR PROFILE IMAGE
  static Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? profileImage,
    bool removeProfileImage = false,
  }) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please login again.');
    }

    final Map<String, dynamic> body = {};

    if (name != null) {
      body['name'] = name.trim();
    }

    if (profileImage != null) {
      body['profileImage'] = profileImage;
    } else if (removeProfileImage) {
      body['profileImage'] = null;
    }

    if (body.isEmpty) {
      throw Exception('No profile changes provided.');
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/auth/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    final data = _handleResponse(response);
    final user = Map<String, dynamic>.from(data['user']);

    await _saveProfileUser(user);

    return user;
  }

  // HANDLE AUTH RESPONSE
  static Map<String, dynamic> _handleAuthResponse(
    http.Response response,
  ) {
    return _handleResponse(response);
  }

  // HANDLE SERVER RESPONSE
  static Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    final Map<String, dynamic> data;

    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Invalid response from server.');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Something went wrong.',
    );
  }

  // GET SAVED TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // GET SAVED USER NAME
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }

  // GET SAVED USER EMAIL
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  // CHECK IF USER IS LOGGED IN
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('profile_image');
  }
}
