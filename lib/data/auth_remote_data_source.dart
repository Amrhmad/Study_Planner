
import '../services/api_service.dart';

class AuthRemoteDataSource {
  final ApiService apiService;

  AuthRemoteDataSource({required this.apiService});

  // Register a new user
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await apiService.post(
      'auth/register',
      {
        'name': name,
        'email': email,
        'password': password,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  // Login an existing user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await apiService.post(
      'auth/login',
      {
        'email': email,
        'password': password,
      },
    );

    return Map<String, dynamic>.from(response);
  }
}
