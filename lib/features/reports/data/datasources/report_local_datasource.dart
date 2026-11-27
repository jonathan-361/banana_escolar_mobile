import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/report.dart';
import 'report_remote_datasource.dart';

/// Persists recently fetched reports and categories in [SharedPreferences]
/// so users can consult them when the device has no network connectivity.
class ReportLocalDataSource {
  ReportLocalDataSource(this._prefs);

  final SharedPreferences? _prefs;

  static const _categoriesKey = 'cache_reports_categories_v1';
  // Prefix includes userId so different users on the same device never share cache.
  static const _listPrefix = 'cache_reports_list_v2_';
  static const _detailPrefix = 'cache_report_detail_v2_';

  Future<void> saveCategories(List<Category> categories) async {
    final prefs = _prefs;
    if (prefs == null) return;
    final payload = categories
        .map((c) => {'id': c.id, 'nombre': c.nombre})
        .toList(growable: false);
    await prefs.setString(_categoriesKey, jsonEncode(payload));
  }

  List<Category>? readCategories() {
    final raw = _prefs?.getString(_categoriesKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => categoryFromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveReportsList(
    PaginatedReports page, {
    required int userId,
    required int pageNumber,
    ReportStatus? status,
    String? search,
  }) async {
    final prefs = _prefs;
    if (prefs == null) return;
    // Only cache when there is no active search (search results are ephemeral).
    if (search != null && search.isNotEmpty) return;
    final payload = {
      'meta': {
        'page': page.page,
        'totalPages': page.totalPages,
        'total': page.total,
      },
      'data': page.data.map(_reportToJson).toList(growable: false),
    };
    await prefs.setString(_listKey(userId, pageNumber, status), jsonEncode(payload));
  }

  PaginatedReports? readReportsList({
    required int userId,
    required int pageNumber,
    ReportStatus? status,
  }) {
    final raw = _prefs?.getString(_listKey(userId, pageNumber, status));
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return paginatedReportsFromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveReportDetail(Report report) async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      '$_detailPrefix${report.id}',
      jsonEncode(_reportToJson(report)),
    );
  }

  Report? readReportDetail(int id) {
    final raw = _prefs?.getString('$_detailPrefix$id');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return reportFromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  String _listKey(int userId, int page, ReportStatus? status) {
    final statusSegment = status == null ? 'all' : reportStatusToApi(status);
    return '${_listPrefix}u${userId}_p${page}_$statusSegment';
  }

  Map<String, dynamic> _reportToJson(Report report) {
    return {
      'id': report.id,
      'folio': report.folio,
      'usuarioId': report.usuarioId,
      'categoriaId': report.categoriaId,
      'tecnicoId': report.tecnicoId,
      'descripcion': report.descripcion,
      'ubicacion': report.ubicacion,
      'prioridad': priorityToApi(report.prioridad),
      'estado': reportStatusToApi(report.estado),
      'creadoEn': report.creadoEn?.toIso8601String(),
      if (report.categoriaNombre != null)
        'categoria': {'nombre': report.categoriaNombre},
      if (report.solicitanteNombre != null)
        'usuario': {'nombre': report.solicitanteNombre},
      if (report.tecnicoNombre != null)
        'tecnico': {'nombre': report.tecnicoNombre},
      if (report.solucion != null)
        'solucion': {
          'descripcion': report.solucion!.descripcion,
          'observaciones': report.solucion!.observaciones,
          'resueltoEn': report.solucion!.resueltoEn?.toIso8601String(),
          if (report.solucion!.tecnicoNombre != null)
            'tecnico': {'nombre': report.solucion!.tecnicoNombre},
        },
      'adjuntos': report.adjuntos
          .map(
            (a) => {
              'id': a.id,
              'url': a.url,
              'mimeType': a.mimeType,
              'sizeBytes': a.sizeBytes,
            },
          )
          .toList(growable: false),
    };
  }
}
