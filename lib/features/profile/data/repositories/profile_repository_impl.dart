import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../users/domain/entities/technician.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<User> me() async {
    try {
      return await _remote.me();
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<bool> setMyAvailability(bool disponible) async {
    try {
      return await _remote.setMyAvailability(disponible);
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<List<Technician>> technicians() async {
    try {
      return await _remote.technicians();
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  }) async {
    try {
      return await _remote.createTechnician(
        nombre: nombre,
        correo: correo,
        password: password,
      );
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } on DioException {
      // La sesión local se limpia aunque falle la revocación remota.
    }
  }
}
