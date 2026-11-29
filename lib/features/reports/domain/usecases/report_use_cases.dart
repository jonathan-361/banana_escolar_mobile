import '../entities/category.dart';
import '../entities/report.dart';
import '../repositories/report_repository.dart';

class ReportUseCases {
  const ReportUseCases(this._repository);

  final ReportRepository _repository;

  Future<List<Category>> categories() => _repository.categories();

  Future<PaginatedReports> list({
    int page = 1,
    int limit = 50,
    ReportStatus? status,
    String? search,
    int? userId,
  }) =>
      _repository.list(
        page: page,
        limit: limit,
        status: status,
        search: search,
        userId: userId,
      );

  Future<Report> detail(int id) => _repository.detail(id);

  Future<Report> create({
    required int categoriaId,
    int? tecnicoId,
    required String descripcion,
    required String ubicacion,
    required Priority prioridad,
  }) =>
      _repository.create(
        categoriaId: categoriaId,
        tecnicoId: tecnicoId,
        descripcion: descripcion,
        ubicacion: ubicacion,
        prioridad: prioridad,
      );

  Future<Report> assignTechnician(int id, int tecnicoId) =>
      _repository.assignTechnician(id, tecnicoId);

  Future<Report> changeStatus(int id, ReportStatus status) =>
      _repository.changeStatus(id, status);

  Future<Report> resolve(
    int id, {
    required String descripcion,
    String? observaciones,
  }) =>
      _repository.resolve(
        id,
        descripcion: descripcion,
        observaciones: observaciones,
      );
}
