import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class AuthKatalogApp extends StatelessWidget {
  const AuthKatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Auth Katalog',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
