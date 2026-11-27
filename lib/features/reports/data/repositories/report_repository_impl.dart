import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_local_datasource.dart';
import '../datasources/report_remote_datasource.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._remote, {ReportLocalDataSource? local})
      : _local = local;

  final ReportRemoteDataSource _remote;
  final ReportLocalDataSource? _local;

  @override
  Future<PaginatedReports> list({
    int page = 1,
    int limit = 50,
    ReportStatus? status,
    String? search,
    int? userId,
  }) async {
    try {
      final result = await _remote.list(
        page: page,
        limit: limit,
        status: status,
        search: search,
      );
      if (userId != null) {
        await _local?.saveReportsList(
          result,
          userId: userId,
          pageNumber: page,
          status: status,
          search: search,
        );
      }
      return result;
    } on DioException catch (error) {
      final failure = mapDioToFailure(error);
      if ((failure is NetworkFailure || failure is TimeoutFailure) && userId != null) {
        final cached = _local?.readReportsList(
          userId: userId,
          pageNumber: page,
          status: status,
        );
        if (cached != null) return cached;
      }
      throw failure;
    }
  }

  @override
  Future<Report> detail(int id) async {
    try {
      final result = await _remote.detail(id);
      await _local?.saveReportDetail(result);
      return result;
    } on DioException catch (error) {
      final failure = mapDioToFailure(error);
      if (failure is NetworkFailure || failure is TimeoutFailure) {
        final cached = _local?.readReportDetail(id);
        if (cached != null) return cached;
      }
      throw failure;
    }
  }

  @override
  Future<Report> create({
    required int categoriaId,
    int? tecnicoId,
    required String descripcion,
    required String ubicacion,
    required Priority prioridad,
  }) async {
    try {
      return await _remote.create(
        categoriaId: categoriaId,
        tecnicoId: tecnicoId,
        descripcion: descripcion,
        ubicacion: ubicacion,
        prioridad: prioridad,
      );
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<Report> assignTechnician(int id, int tecnicoId) async {
    try {
      return await _remote.assignTechnician(id, tecnicoId);
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<List<Category>> categories() async {
    try {
      final result = await _remote.categories();
      await _local?.saveCategories(result);
      return result;
    } on DioException catch (error) {
      final failure = mapDioToFailure(error);
      if (failure is NetworkFailure || failure is TimeoutFailure) {
        final cached = _local?.readCategories();
        if (cached != null) return cached;
      }
      throw failure;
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
