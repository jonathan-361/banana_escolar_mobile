import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/presentation/auth_providers.dart';
import '../../../features/reports/presentation/new_report_page.dart';
import '../../../features/reports/presentation/report_detail_page.dart';
import '../../../features/reports/presentation/reports_page.dart';
import '../app_routes.dart';

StatefulShellBranch buildReportsBranch(
  GlobalKey<NavigatorState> rootNavigatorKey,
) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutePaths.reports,
        name: AppRouteNames.reports,
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            final user = ref.watch(authControllerProvider).asData?.value;
            if (user == null) return const SizedBox.shrink();
            return ReportsPage(user: user);
          },
        ),
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: AppRoutePaths.reportDetailSegment,
            name: AppRouteNames.reportDetail,
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              if (id == null) {
                return const Scaffold(
                  body: Center(child: Text('Reporte no válido')),
                );
              }
              return ReportDetailPage(reportId: id);
            },
          ),
        ],
      ),
    ],
  );
}

StatefulShellBranch buildNewReportBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutePaths.newReport,
        name: AppRouteNames.newReport,
        builder: (context, state) => const NewReportPage(),
      ),
    ],
  );
}
