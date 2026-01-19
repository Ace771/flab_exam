import 'package:flutter/material.dart';
import 'controllers/theme_controller.dart';
import 'controllers/session_controller.dart';
import 'data/leave_store.dart';
import 'theme/app_theme.dart';

import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/user_leave_list_screen.dart';
import 'screens/admin_panel_screen.dart';

void main() => runApp(const HRDemoApp());

class HRDemoApp extends StatefulWidget {
  const HRDemoApp({super.key});
  @override
  State<HRDemoApp> createState() => _HRDemoAppState();
}

class _HRDemoAppState extends State<HRDemoApp> {
  final theme = ThemeController();
  final session = SessionController();
  final store = LeaveStore();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([theme, session, store]),
      builder: (_, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: theme.mode,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: OnboardingScreen(theme: theme),
          routes: {
            '/login': (_) => LoginScreen(theme: theme, session: session),
            '/dashboard': (_) => DashboardScreen(theme: theme, session: session, store: store),
            '/userLeaves': (_) => UserLeaveListScreen(theme: theme, session: session, store: store),
            '/admin': (_) => AdminPanelScreen(theme: theme, session: session, store: store),
          },
        );
      },
    );
  }
}
