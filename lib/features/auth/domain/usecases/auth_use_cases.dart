import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class AuthUseCases {
  const AuthUseCases(this._repository);

  final AuthRepository _repository;

  Future<User> login({required String correo, required String password}) =>
      _repository.login(correo: correo, password: password);

  Future<User?> restore() => _repository.restore();

  Future<void> logout() => _repository.logout();
}
