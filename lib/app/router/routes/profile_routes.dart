import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/presentation/auth_providers.dart';
import '../../../features/profile/presentation/profile_page.dart';
import '../app_routes.dart';

StatefulShellBranch buildProfileBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutePaths.profile,
        name: AppRouteNames.profile,
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            final user = ref.watch(authControllerProvider).asData?.value;
            if (user == null) return const SizedBox.shrink();
            return ProfilePage(user: user);
          },
        ),
      ),
    ],
  );
}
