import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/tasks/add_task_screen.dart';
import 'screens/tasks/task_details_screen.dart';
import 'services/app_scope.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';

/// Build with `--dart-define=FLOWTASK_SHOTS=true` to open a single screen from
/// the URL (`?screen=home`), used to compare the app with the design PNGs.
/// Normal builds never take this path.
const kShots = bool.fromEnvironment('FLOWTASK_SHOTS');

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
          final dark = appState.currentUser?.theme == 'dark';
          SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          ));
          return MaterialApp(
            title: 'FlowTask',
            debugShowCheckedModeBanner: false,
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            home: KeyedSubtree(
              key: ValueKey(dark),
              child: kShots ? _shot(appState) : _home(appState),
            ),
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

  Widget _shot(AppState state) {
    String id(String title) => state.tasks.firstWhere((t) => t.title == title).id;
    switch (Uri.base.queryParameters['screen']) {
      case 'onboarding':
        return const OnboardingScreen();
      case 'login':
        return const LoginScreen();
      case 'register':
        return const RegisterScreen();
      case 'calendar':
        return const MainShell(initialIndex: 1);
      case 'tasks':
        return const MainShell(initialIndex: 2);
      case 'profile':
        return const MainShell(initialIndex: 3);
      case 'add':
        return const AddTaskScreen();
      case 'edit':
        return AddTaskScreen(editTaskId: id('Sign-off on Core Banking UI Audit'));
      case 'details':
        return TaskDetailsScreen(taskId: id('Sign-off on Core Banking UI Audit'));
      default:
        return const MainShell();
    }
  }
}
