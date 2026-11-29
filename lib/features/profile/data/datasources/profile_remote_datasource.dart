import 'package:dio/dio.dart';

import '../../../auth/data/datasources/auth_remote_datasource.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../users/data/datasources/user_remote_datasource.dart';
import '../../../users/domain/entities/technician.dart';

/// Datasource remoto para el perfil del usuario autenticado.
///
/// Delega a los datasources de [auth] y [users] para evitar
/// duplicar lógica de red; añade únicamente las operaciones
/// propias del perfil.
class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._dio);

  final Dio _dio;

  Future<User> me() {
    return AuthRemoteDataSource(_dio).me();
  }

  Future<bool> setMyAvailability(bool disponible) {
    return UserRemoteDataSource(_dio).setMyAvailability(disponible);
  }

  Future<List<Technician>> technicians() {
    return UserRemoteDataSource(_dio).technicians();
  }

  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  }) {
    return UserRemoteDataSource(_dio).createTechnician(
      nombre: nombre,
      correo: correo,
      password: password,
    );
  }

  Future<void> logout() {
    return AuthRemoteDataSource(_dio).logout();
  }
}
