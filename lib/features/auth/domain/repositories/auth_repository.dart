import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<User> login({required String correo, required String password});

  Future<User?> restore();

  Future<void> logout();
}
