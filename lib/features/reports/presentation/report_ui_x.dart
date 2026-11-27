import '../domain/entities/report.dart';

extension ReportStatusUiX on ReportStatus {
  String get label => switch (this) {
        ReportStatus.pendiente => 'Pendiente',
        ReportStatus.enProceso => 'En proceso',
        ReportStatus.completado => 'Completado',
      };
}

extension PriorityUiX on Priority {
  String get label => switch (this) {
        Priority.baja => 'Baja',
        Priority.media => 'Media',
        Priority.alta => 'Alta',
      };
}
