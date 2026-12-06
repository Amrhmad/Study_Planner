
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // عنوان السيرفر المحلي - سنعدّله عند تجهيز Backend
  static const String baseUrl = 'http://localhost:3000/api';

  // إرسال طلب GET
  Future<dynamic> get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    return _handleResponse(response);
  }

  // إرسال طلب POST
  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // معالجة استجابة السيرفر
  dynamic _handleResponse(http.Response response) {
    final body = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : null;

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return body;
    }

    throw Exception(
      'API Error: ${response.statusCode} - ${response.body}',
    );
  }
}
