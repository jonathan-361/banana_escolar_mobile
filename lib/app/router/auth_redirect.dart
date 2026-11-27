import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/entities/user.dart';
import 'app_routes.dart';

/// Pure redirect resolver based on authentication state, user role, and current path.
String? resolveAuthRedirect({
  required AsyncValue<User?> auth,
  required String matchedLocation,
}) {
  if (auth.isLoading) {
    return matchedLocation == AppRoutePaths.splash ? null : AppRoutePaths.splash;
  }

  final user = auth.asData?.value;
  if (user == null) {
    return matchedLocation == AppRoutePaths.login ? null : AppRoutePaths.login;
  }

  if (matchedLocation == AppRoutePaths.login ||
      matchedLocation == AppRoutePaths.splash) {
    return AppRoutePaths.reports;
  }

  if (user.rol != UserRole.usuario &&
      matchedLocation == AppRoutePaths.newReport) {
    return AppRoutePaths.reports;
  }

  return null;
}

/// Bridges Riverpod auth state changes to GoRouter's refreshListenable.
class RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}
