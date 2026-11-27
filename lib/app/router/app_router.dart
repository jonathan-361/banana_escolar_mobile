import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../home_shell.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';
import 'routes/assistant_routes.dart';
import 'routes/auth_routes.dart';
import 'routes/profile_routes.dart';
import 'routes/reports_routes.dart';

final rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(debugLabel: 'root'),
);

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = ref.watch(rootNavigatorKeyProvider);
  final refreshNotifier = RouterRefreshNotifier();

  ref.listen(authControllerProvider, (_, _) {
    refreshNotifier.notify();
  });
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutePaths.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => resolveAuthRedirect(
      auth: ref.read(authControllerProvider),
      matchedLocation: state.matchedLocation,
    ),
    routes: [
      ...buildAuthRoutes(),
      ...buildAssistantRoutes(rootNavigatorKey),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          buildReportsBranch(rootNavigatorKey),
          buildNewReportBranch(),
          buildProfileBranch(),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
