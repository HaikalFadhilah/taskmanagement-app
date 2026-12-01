import 'package:flutter/material.dart';

import '../services/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_bottom_nav.dart';
import 'calendar/calendar_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'tasks/add_task_screen.dart';
import 'tasks/my_tasks_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  String _taskFilter = 'all';
  bool _focusSearch = false;

  void _openAddTask() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppScope.of(context); // subscribe
    final screens = [
      HomeScreen(
        onSeeMore: () => setState(() { _index = 2; _taskFilter = 'all'; _focusSearch = false; }),
        onOpenSearch: () => setState(() { _index = 2; _taskFilter = 'all'; _focusSearch = true; }),
        onAdd: _openAddTask,
      ),
      CalendarScreen(onAdd: _openAddTask),
      MyTasksScreen(onAdd: _openAddTask, initialFilter: _taskFilter, focusSearch: _focusSearch),
      const ProfileScreen(),
    ];

    final showFab = _index != 3;
    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      floatingActionButton: showFab
          ? SizedBox(
              width: 58,
              height: 58,
              child: FloatingActionButton(
                onPressed: _openAddTask,
                backgroundColor: Colors.transparent,
                elevation: 0,
                shape: const CircleBorder(),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: AppColors.gradientPrimary,
                    shape: BoxShape.circle,
                    boxShadow: AppShadow.fab,
                  ),
                  child: const Center(
                    child: Icon(Icons.add, color: Colors.white, size: 30),
                  ),
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
