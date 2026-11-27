import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../domain/entities/technician.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._remote);

  final UserRemoteDataSource _remote;

  @override
  Future<List<Technician>> technicians() async {
    try {
      return await _remote.technicians();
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
}
