import 'package:dio/dio.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/report.dart';

ReportStatus reportStatusFromApi(String value) {
  switch (value) {
    case 'en_proceso':
      return ReportStatus.enProceso;
    case 'completado':
      return ReportStatus.completado;
    default:
      return ReportStatus.pendiente;
  }
}

String reportStatusToApi(ReportStatus status) => switch (status) {
      ReportStatus.pendiente => 'pendiente',
      ReportStatus.enProceso => 'en_proceso',
      ReportStatus.completado => 'completado',
    };

Priority priorityFromApi(String value) {
  switch (value) {
    case 'alta':
      return Priority.alta;
    case 'baja':
      return Priority.baja;
    default:
      return Priority.media;
  }
}

String priorityToApi(Priority priority) => switch (priority) {
      Priority.baja => 'baja',
      Priority.media => 'media',
      Priority.alta => 'alta',
    };

Category categoryFromJson(Map<String, dynamic> json) {
  return Category(
    id: (json['id'] as num).toInt(),
    nombre: json['nombre'] as String,
  );
}

Attachment attachmentFromJson(Map<String, dynamic> json) {
  return Attachment(
    id: (json['id'] as num).toInt(),
    url: json['url'] as String? ?? '',
    mimeType: json['mimeType'] as String? ?? 'image/jpeg',
    sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
  );
}

Solution solutionFromJson(Map<String, dynamic> json) {
  final tecnico = json['tecnico'];
  return Solution(
    descripcion: json['descripcion'] as String? ?? '',
    observaciones: json['observaciones'] as String?,
    resueltoEn: DateTime.tryParse(json['resueltoEn'] as String? ?? ''),
    tecnicoNombre:
        tecnico is Map<String, dynamic> ? tecnico['nombre'] as String? : null,
  );
}

Report reportFromJson(Map<String, dynamic> json) {
  final categoria = json['categoria'];
  final usuario = json['usuario'];
  final tecnico = json['tecnico'];
  final solucion = json['solucion'];
  final adjuntos = json['adjuntos'];

  return Report(
    id: (json['id'] as num).toInt(),
    folio: json['folio'] as String,
    usuarioId: (json['usuarioId'] as num).toInt(),
    categoriaId: (json['categoriaId'] as num).toInt(),
    tecnicoId: (json['tecnicoId'] as num?)?.toInt(),
    descripcion: json['descripcion'] as String? ?? '',
    ubicacion: json['ubicacion'] as String? ?? '',
    prioridad: priorityFromApi(json['prioridad'] as String? ?? 'media'),
    estado: reportStatusFromApi(json['estado'] as String? ?? 'pendiente'),
    creadoEn: DateTime.tryParse(json['creadoEn'] as String? ?? ''),
    categoriaNombre: categoria is Map<String, dynamic>
        ? categoria['nombre'] as String?
        : null,
    solicitanteNombre:
        usuario is Map<String, dynamic> ? usuario['nombre'] as String? : null,
    tecnicoNombre:
        tecnico is Map<String, dynamic> ? tecnico['nombre'] as String? : null,
    solucion:
        solucion is Map<String, dynamic> ? solutionFromJson(solucion) : null,
    adjuntos: adjuntos is List
        ? adjuntos
            .whereType<Map<String, dynamic>>()
            .map(attachmentFromJson)
            .toList(growable: false)
        : const [],
  );
}

PaginatedReports paginatedReportsFromJson(Map<String, dynamic> json) {
  final meta = json['meta'] as Map<String, dynamic>? ?? const {};
  final data = json['data'];
  return PaginatedReports(
    data: data is List
        ? data
            .whereType<Map<String, dynamic>>()
            .map(reportFromJson)
            .toList(growable: false)
        : const [],
    page: (meta['page'] as num?)?.toInt() ?? 1,
    totalPages: (meta['totalPages'] as num?)?.toInt() ?? 1,
    total: (meta['total'] as num?)?.toInt() ?? 0,
  );
}

class ReportRemoteDataSource {
  ReportRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PaginatedReports> list({
    int page = 1,
    int limit = 50,
    ReportStatus? status,
    String? search,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/reports',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (status != null) 'status': reportStatusToApi(status),
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return paginatedReportsFromJson(response.data!);
  }

  Future<Report> detail(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/reports/$id');
    return reportFromJson(response.data!);
  }

  Future<Report> create({
    required int categoriaId,
    int? tecnicoId,
    required String descripcion,
    required String ubicacion,
    required Priority prioridad,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/reports',
      data: {
        'categoriaId': categoriaId,
        if (tecnicoId != null) 'tecnicoId': tecnicoId,
        'descripcion': descripcion,
        'ubicacion': ubicacion,
        'prioridad': priorityToApi(prioridad),
      },
    );
    return reportFromJson(response.data!);
  }

  Future<Report> assignTechnician(int id, int tecnicoId) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/reports/$id/assignment',
      data: {'tecnicoId': tecnicoId},
    );
    return reportFromJson(response.data!);
  }

  Future<List<Category>> categories() async {
    final response = await _dio.get<List<dynamic>>('/categories');
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(categoryFromJson)
        .toList(growable: false);
  }

  Future<Report> changeStatus(int id, ReportStatus status) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/reports/$id/status',
      data: {'estado': reportStatusToApi(status)},
    );
    return reportFromJson(response.data!);
  }

  Future<Report> resolve(
    int id, {
    required String descripcion,
    String? observaciones,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/reports/$id/solution',
      data: {
        'descripcion': descripcion,
        if (observaciones != null && observaciones.isNotEmpty)
          'observaciones': observaciones,
      },
    );
    return reportFromJson(response.data!);
  }
}
