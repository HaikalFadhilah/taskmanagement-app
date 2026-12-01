import 'package:flutter/material.dart';

import '../services/app_scope.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
import '../ui/task_parts.dart';
import 'calendar/calendar_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'tasks/add_task_screen.dart';
import 'tasks/my_tasks_screen.dart';

/// Height of the bottom nav without the device inset (design: 84).
const double kNavHeight = 84;

/// Last tab, kept across a full palette rebuild (dark-mode toggle recreates
/// the shell so every widget picks up the new colours).
int _lastTab = 0;

class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index;
  String _taskFilter = 'all';
  int _searchRequest = 0;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex != 0 ? widget.initialIndex : _lastTab;
  }

  void _openAddTask() => Navigator.of(context).push(sheetRoute(const AddTaskScreen()));

  @override
  Widget build(BuildContext context) {
    AppScope.of(context);
    final screens = [
      HomeScreen(
        onSeeMore: () => setState(() {
          _index = _lastTab = 2;
          _taskFilter = 'all';
        }),
        onSeeOngoing: () => setState(() {
          _index = _lastTab = 2;
          _taskFilter = 'in_progress';
        }),
        onOpenSearch: () => setState(() {
          _index = _lastTab = 2;
          _taskFilter = 'all';
          _searchRequest++;
        }),
      ),
      const CalendarScreen(),
      MyTasksScreen(filter: _taskFilter, searchRequest: _searchRequest),
      const ProfileScreen(),
    ];
    final inset = MediaQuery.paddingOf(context).bottom;
    final navH = kNavHeight + (inset > 20 ? inset - 20 : 0);
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(
          child: IndexedStack(index: _index, children: [
            for (var i = 0; i < screens.length; i++) TabFade(active: i == _index, child: screens[i]),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AppBottomNav(index: _index, onTap: (i) => setState(() {
            _index = _lastTab = i;
          })),
        ),
        Positioned(
          right: 20,
          bottom: navH + 16,
          child: AnimatedScale(
            scale: _index != 3 ? 1 : 0,
            duration: motion(context, kBase),
            curve: _index != 3 ? Curves.easeOutBack : Curves.easeInCubic,
            child: IgnorePointer(ignoring: _index == 3, child: Fab(onTap: _openAddTask)),
          ),
        ),
      ]),
    );
  }
}
