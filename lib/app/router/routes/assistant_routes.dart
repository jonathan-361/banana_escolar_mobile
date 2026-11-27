import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../features/assistant/presentation/assistant_page.dart';
import '../app_routes.dart';

List<RouteBase> buildAssistantRoutes(
  GlobalKey<NavigatorState> rootNavigatorKey,
) {
  return [
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutePaths.assistant,
      name: AppRouteNames.assistant,
      builder: (context, state) => const AssistantPage(),
    ),
  ];
}
