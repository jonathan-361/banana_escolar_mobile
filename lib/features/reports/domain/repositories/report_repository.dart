import '../entities/category.dart';
import '../entities/report.dart';

abstract interface class ReportRepository {
  Future<PaginatedReports> list({
    int page = 1,
    int limit = 50,
    ReportStatus? status,
    String? search,
    int? userId,
  });

  Future<Report> detail(int id);

  Future<Report> create({
    required int categoriaId,
    int? tecnicoId,
    required String descripcion,
    required String ubicacion,
    required Priority prioridad,
  });

  Future<List<Category>> categories();

  Future<Report> assignTechnician(int id, int tecnicoId);

  Future<Report> changeStatus(int id, ReportStatus status);

  Future<Report> resolve(
    int id, {
    required String descripcion,
    String? observaciones,
  });
}
