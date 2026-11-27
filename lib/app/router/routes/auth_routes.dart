import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_failure.dart';
import '../../../features/auth/presentation/auth_providers.dart';
import '../../../features/auth/presentation/login_page.dart';
import '../../../features/auth/presentation/splash_page.dart';
import '../app_routes.dart';

List<RouteBase> buildAuthRoutes() {
  return [
    GoRoute(
      path: AppRoutePaths.splash,
      name: AppRouteNames.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutePaths.login,
      name: AppRouteNames.login,
      builder: (context, state) => Consumer(
        builder: (context, ref, _) {
          final initialError = ref
              .read(authControllerProvider)
              .whenOrNull(error: (error, _) => describeFailure(error));
          return LoginPage(initialError: initialError);
        },
      ),
    ),
  ];
}
