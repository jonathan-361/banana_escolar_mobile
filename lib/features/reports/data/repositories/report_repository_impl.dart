import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_datasource.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._remote);

  final ReportRemoteDataSource _remote;

  @override
  Future<PaginatedReports> list({
    int page = 1,
    int limit = 50,
    ReportStatus? status,
  }) async {
    try {
      return await _remote.list(page: page, limit: limit, status: status);
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<Report> detail(int id) async {
    try {
      return await _remote.detail(id);
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<Report> create({
    required int categoriaId,
    required String descripcion,
    required String ubicacion,
    required Priority prioridad,
  }) async {
    try {
      return await _remote.create(
        categoriaId: categoriaId,
        descripcion: descripcion,
        ubicacion: ubicacion,
        prioridad: prioridad,
      );
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<List<Category>> categories() async {
    try {
      return await _remote.categories();
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<Report> changeStatus(int id, ReportStatus status) async {
    try {
      return await _remote.changeStatus(id, status);
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<Report> resolve(
    int id, {
    required String descripcion,
    String? observaciones,
  }) async {
    try {
      return await _remote.resolve(
        id,
        descripcion: descripcion,
        observaciones: observaciones,
      );
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }
}
