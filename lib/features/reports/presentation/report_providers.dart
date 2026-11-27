import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di/providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/entities/category.dart';
import '../domain/entities/report.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) {
  return ref.watch(reportRepositoryProvider).categories();
});

class ReportsPageController extends Notifier<int> {
  @override
  int build() => 1;

  void setPage(int page) => state = page;

  void reset() => state = 1;
}

final reportsPageProvider =
    NotifierProvider<ReportsPageController, int>(ReportsPageController.new);

class ReportsStatusController extends Notifier<ReportStatus?> {
  @override
  ReportStatus? build() => null;

  void setStatus(ReportStatus? status) => state = status;
}

final reportsStatusProvider =
    NotifierProvider<ReportsStatusController, ReportStatus?>(
  ReportsStatusController.new,
);

class ReportsSearchController extends Notifier<String> {
  @override
  String build() => '';

  void setSearch(String value) => state = value;

  void clear() => state = '';
}

final reportsSearchProvider =
    NotifierProvider<ReportsSearchController, String>(ReportsSearchController.new);

final reportsProvider = FutureProvider<PaginatedReports>((ref) {
  final page = ref.watch(reportsPageProvider);
  final status = ref.watch(reportsStatusProvider);
  final search = ref.watch(reportsSearchProvider);
  final userId = ref.watch(authControllerProvider).asData?.value?.id;

  // Always fetch fresh from the server; cache is only a network-failure fallback.
  return ref.watch(reportRepositoryProvider).list(
        page: page,
        status: status,
        search: search.isEmpty ? null : search,
        userId: userId,
      );
});

final reportDetailProvider = FutureProvider.family<Report, int>((ref, id) {
  return ref.watch(reportRepositoryProvider).detail(id);
});

class ReportActionsController extends Notifier<void> {
  @override
  void build() {}

  Future<Report> create({
    required int categoriaId,
    int? tecnicoId,
    required String descripcion,
    required String ubicacion,
    required Priority prioridad,
  }) async {
    final report = await ref.read(reportRepositoryProvider).create(
          categoriaId: categoriaId,
          tecnicoId: tecnicoId,
          descripcion: descripcion,
          ubicacion: ubicacion,
          prioridad: prioridad,
        );
    ref.read(reportsPageProvider.notifier).reset();
    ref.read(reportsStatusProvider.notifier).setStatus(null);
    ref.read(reportsSearchProvider.notifier).clear();
    ref.invalidate(reportsProvider);
    return report;
  }

  Future<void> assignTechnician(int reportId, int tecnicoId) async {
    await ref.read(reportRepositoryProvider).assignTechnician(reportId, tecnicoId);
    ref.invalidate(reportDetailProvider(reportId));
    ref.invalidate(reportsProvider);
  }

  Future<void> changeStatus(int reportId, ReportStatus status) async {
    await ref.read(reportRepositoryProvider).changeStatus(reportId, status);
    ref.invalidate(reportDetailProvider(reportId));
    ref.invalidate(reportsProvider);
  }

  Future<void> resolve(
    int reportId, {
    required String descripcion,
    String? observaciones,
  }) async {
    await ref.read(reportRepositoryProvider).resolve(
          reportId,
          descripcion: descripcion,
          observaciones: observaciones,
        );
    ref.invalidate(reportDetailProvider(reportId));
    ref.invalidate(reportsProvider);
  }
}

final reportActionsProvider =
    NotifierProvider<ReportActionsController, void>(ReportActionsController.new);
