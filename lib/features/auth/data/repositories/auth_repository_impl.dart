import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remote, required this.storage});

  final AuthRemoteDataSource remote;
  final TokenStorage storage;

  @override
  Future<User> login({required String correo, required String password}) async {
    try {
      final result = await remote.login(correo: correo, password: password);
      await storage.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      return result.user;
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<User?> restore() async {
    final accessToken = await storage.readAccessToken();
    if (accessToken == null || accessToken.isEmpty) return null;
    try {
      return await remote.me();
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await storage.clear();
      }
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await remote.logout();
    } on DioException {
      // Se limpia la sesión local aunque falle la revocación remota.
    } finally {
      await storage.clear();
    }
  }
}
