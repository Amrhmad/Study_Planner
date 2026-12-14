import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';

  // ================= AUTH =================

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      }),
    );

    final data = _handleResponse(response);
    await _saveUserSession(data);
    return data;
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim().toLowerCase(),
        'password': password,
      }),
    );

    final data = _handleResponse(response);
    await _saveUserSession(data);
    return data;
  }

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

  // ================= PASSWORD RECOVERY =================

  static Future<void> forgotPassword({
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim().toLowerCase(),
      }),
    );

    _handleResponse(response);
  }

  static Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim().toLowerCase(),
        'code': code.trim(),
        'newPassword': newPassword,
      }),
    );

    _handleResponse(response);
  }

  // ================= PROFILE =================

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

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: await _authHeaders(),
    );

    final data = _handleResponse(response);
    final user = Map<String, dynamic>.from(data['user']);

    await _saveProfileUser(user);
    return user;
  }

  static Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? profileImage,
    bool removeProfileImage = false,
  }) async {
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
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );

    final data = _handleResponse(response);
    final user = Map<String, dynamic>.from(data['user']);

    await _saveProfileUser(user);
    return user;
  }

  // ================= TASKS =================

  static Future<List<Map<String, dynamic>>> getTasks() async {
    final response = await http.get(
      Uri.parse('$baseUrl/tasks'),
      headers: await _authHeaders(),
    );

    final data = _handleResponse(response);
    final tasks = data['tasks'] as List;

    return tasks.map((task) => Map<String, dynamic>.from(task)).toList();
  }

  static Future<void> addTask({
    required String title,
    required String subject,
    String priority = 'Medium',
    String? dueDate,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'title': title.trim(),
        'subject': subject.trim(),
        'priority': priority,
        'due_date': dueDate,
      }),
    );

    _handleResponse(response);
  }

  static Future<void> updateTask({
    required int id,
    required String title,
    required String subject,
    required String priority,
    String? dueDate,
    required bool done,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'title': title.trim(),
        'subject': subject.trim(),
        'priority': priority,
        'due_date': dueDate,
        'done': done ? 1 : 0,
      }),
    );

    _handleResponse(response);
  }

  static Future<void> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: await _authHeaders(),
    );

    _handleResponse(response);
  }

  // ================= EXAMS =================

  static Future<List<Map<String, dynamic>>> getExams() async {
    final response = await http.get(
      Uri.parse('$baseUrl/exams'),
      headers: await _authHeaders(),
    );

    final data = _handleResponse(response);
    final exams = data['exams'] as List;

    return exams.map((exam) => Map<String, dynamic>.from(exam)).toList();
  }

  static Future<void> addExam({
    required String subject,
    required DateTime date,
  }) async {
    final examDate = '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    final response = await http.post(
      Uri.parse('$baseUrl/exams'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'subject': subject.trim(),
        'exam_date': examDate,
      }),
    );

    _handleResponse(response);
  }

  static Future<void> deleteExam(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/exams/$id'),
      headers: await _authHeaders(),
    );

    _handleResponse(response);
  }

  // ================= SCHEDULE =================

  static Future<List<Map<String, dynamic>>> getSchedule() async {
    final response = await http.get(
      Uri.parse('$baseUrl/schedule'),
      headers: await _authHeaders(),
    );

    final data = _handleResponse(response);
    final items = data['schedule'] as List;

    return items.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  static Future<void> addSchedule({
    required String day,
    required String time,
    required String subject,
    required String location,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/schedule'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'day': day,
        'time': time,
        'subject': subject.trim(),
        'location': location.trim(),
      }),
    );

    _handleResponse(response);
  }

  static Future<void> deleteSchedule(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/schedule/$id'),
      headers: await _authHeaders(),
    );

    _handleResponse(response);
  }

  // ================= AI ASSISTANT =================

  static Future<String> sendAiMessage({
    required String message,
    required List<Map<String, String>> history,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/ai/chat'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'message': message,
        'history': history,
      }),
    );

    final data = _handleResponse(response);

    return data['reply']?.toString() ?? 'I could not generate a response.';
  }

  // ================= AUTOMATIC STUDY PLAN =================

  static Future<Map<String, dynamic>> generateStudyPlan({
    int availableMinutes = 180,
    String language = 'ar',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/study-plan/generate'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'availableMinutes': availableMinutes,
        'language': language,
      }),
    );

    final data = _handleResponse(response);

    return Map<String, dynamic>.from(data['plan']);
  }

  // ================= SAVE STUDY PLAN TO SCHEDULE =================

  static Future<int> saveStudyPlanToSchedule(
    Map<String, dynamic> plan,
  ) async {
    final days = plan['days'];

    if (days is! List) {
      throw Exception('Invalid study plan.');
    }

    const dayNames = {
      DateTime.monday: 'Mon',
      DateTime.tuesday: 'Tue',
      DateTime.wednesday: 'Wed',
      DateTime.thursday: 'Thu',
      DateTime.friday: 'Fri',
      DateTime.saturday: 'Sat',
      DateTime.sunday: 'Sun',
    };

    int savedCount = 0;

    for (final day in days) {
      if (day is! Map) continue;

      final dateValue = day['date']?.toString();

      if (dateValue == null) continue;

      final date = DateTime.tryParse(dateValue);

      if (date == null) continue;

      final sessions = day['sessions'];

      if (sessions is! List) continue;

      for (final session in sessions) {
        if (session is! Map) continue;

        final subject = session['subject']?.toString() ?? '';
        final time = session['startTime']?.toString() ?? '';

        if (subject.trim().isEmpty || time.trim().isEmpty) {
          continue;
        }

        await addSchedule(
          day: dayNames[date.weekday]!,
          time: time,
          subject: subject,
          location: 'AI Study Plan',
        );

        savedCount++;
      }
    }

    return savedCount;
  }

  // ================= HELPERS =================

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please login again.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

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

    throw Exception(data['message'] ?? 'Something went wrong.');
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('profile_image');
  }
}
