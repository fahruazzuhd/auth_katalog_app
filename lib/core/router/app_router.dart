import 'package:go_router/go_router.dart';

import '../../presentation/placeholder/placeholder_page.dart';

abstract final class AppRoutes {
  static const root = '/';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.root,
  routes: [
    GoRoute(
      path: AppRoutes.root,
      builder: (context, state) => const PlaceholderPage(),
    ),
  ],
);
