import 'package:flutter/material.dart';

import '../core/api/models/auth_session.dart';
import '../core/config/app_theme.dart';
import '../core/constants/app_strings.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/inspector/presentation/pages/inspector_home_page.dart';
import '../features/supervisor/presentation/pages/supervisor_home_page.dart';

class App extends StatelessWidget {
  const App({super.key, this.initialSession});

  final AuthSession? initialSession;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: _resolveHome(initialSession),
    );
  }

  Widget _resolveHome(AuthSession? session) {
    if (session == null || session.isExpired) {
      return const LoginPage();
    }

    final roleSlug = session.user.role?.slug?.toLowerCase().trim();
    final roleId = session.user.roleId;
    final isSupervisor = roleSlug == 'supervisor' || roleSlug == 'admin' || roleId == 2;
    if (isSupervisor) {
      return const SupervisorHomePage();
    }

    return const InspectorHomePage();
  }
}
