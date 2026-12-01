import 'package:flutter/material.dart';

import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'services/app_scope.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';

class FlowTaskApp extends StatelessWidget {
  final AppState appState;
  const FlowTaskApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: appState,
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'FlowTask',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: _home(appState),
          );
        },
      ),
    );
  }

  Widget _home(AppState state) {
    if (!state.onboardingDone) return const OnboardingScreen();
    if (!state.isLoggedIn) return const LoginScreen();
    return const MainShell();
  }
}
