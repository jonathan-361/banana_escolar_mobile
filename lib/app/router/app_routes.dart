abstract final class AppRoutePaths {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String reports = '/reports';
  static const String reportDetailSegment = ':id';
  static const String newReport = '/new-report';
  static const String profile = '/profile';
  static const String assistant = '/assistant';

  static String reportDetail(int id) => '$reports/$id';
}

abstract final class AppRouteNames {
  static const String splash = 'splash';
  static const String login = 'login';
  static const String reports = 'reports';
  static const String reportDetail = 'report-detail';
  static const String newReport = 'new-report';
  static const String profile = 'profile';
  static const String assistant = 'assistant';
}
