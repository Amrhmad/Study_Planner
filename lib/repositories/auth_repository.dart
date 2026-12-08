
import '../data/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepository({required this.remoteDataSource});

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await remoteDataSource.register(
      name: name,
      email: email,
      password: password,
    );

    return UserModel.fromJson(response['user']);
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await remoteDataSource.login(
      email: email,
      password: password,
    );

    return UserModel.fromJson(response['user']);
  }
}
