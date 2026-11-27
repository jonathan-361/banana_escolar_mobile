enum ReportStatus {
  pendiente,
  enProceso,
  completado,
}

enum Priority {
  baja,
  media,
  alta,
}

class Attachment {
  const Attachment({
    required this.id,
    required this.url,
    required this.mimeType,
    required this.sizeBytes,
  });

  final int id;
  final String url;
  final String mimeType;
  final int sizeBytes;
}

class Solution {
  const Solution({
    required this.descripcion,
    required this.observaciones,
    required this.resueltoEn,
    required this.tecnicoNombre,
  });

  final String descripcion;
  final String? observaciones;
  final DateTime? resueltoEn;
  final String? tecnicoNombre;
}

class Report {
  const Report({
    required this.id,
    required this.folio,
    required this.usuarioId,
    required this.categoriaId,
    required this.tecnicoId,
    required this.descripcion,
    required this.ubicacion,
    required this.prioridad,
    required this.estado,
    required this.creadoEn,
    required this.categoriaNombre,
    required this.solicitanteNombre,
    required this.tecnicoNombre,
    required this.solucion,
    required this.adjuntos,
  });

  final int id;
  final String folio;
  final int usuarioId;
  final int categoriaId;
  final int? tecnicoId;
  final String descripcion;
  final String ubicacion;
  final Priority prioridad;
  final ReportStatus estado;
  final DateTime? creadoEn;
  final String? categoriaNombre;
  final String? solicitanteNombre;
  final String? tecnicoNombre;
  final Solution? solucion;
  final List<Attachment> adjuntos;
}

class PaginatedReports {
  const PaginatedReports({
    required this.data,
    required this.page,
    required this.totalPages,
    required this.total,
  });

  final List<Report> data;
  final int page;
  final int totalPages;
  final int total;
}
