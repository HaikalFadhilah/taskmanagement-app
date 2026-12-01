import 'package:flutter/material.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';
import '../../ui/task_parts.dart';
import 'task_details_screen.dart';

class MyTasksScreen extends StatefulWidget {
  final String filter;
  final int searchRequest;
  const MyTasksScreen({super.key, this.filter = 'all', this.searchRequest = 0});

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

enum _Sort { recent, due, priority }

class _MyTasksScreenState extends State<MyTasksScreen> {
  late String _filter = widget.filter;
  _Sort _sort = _Sort.recent;
  final _search = TextEditingController();
  final _focus = FocusNode();

  @override
  void didUpdateWidget(covariant MyTasksScreen old) {
    super.didUpdateWidget(old);
    if (old.filter != widget.filter) _filter = widget.filter;
    if (old.searchRequest != widget.searchRequest) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _cycleSort() {
    setState(() => _sort = _Sort.values[(_sort.index + 1) % _Sort.values.length]);
    final label = {_Sort.recent: 'terbaru', _Sort.due: 'tanggal', _Sort.priority: 'prioritas'}[_sort];
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Diurutkan berdasarkan $label'), duration: const Duration(seconds: 1)));
  }

  static const _pri = {'high': 0, 'medium': 1, 'low': 2};

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final all = state.tasks;
    final q = _search.text.trim().toLowerCase();
    final now = DateTime.now();
    final active = all.where((t) => t.status != 'done').length;
    final doneToday = all.where((t) {
      final c = t.completedAt == null ? null : DateTime.tryParse(t.completedAt!);
      return c != null && sameDay(c, now);
    }).length;
    int count(String f) => f == 'all' ? all.length : all.where((t) => t.status == f).length;

    final list = all.where((t) {
      if (_filter != 'all' && t.status != _filter) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          (t.project ?? '').toLowerCase().contains(q) ||
          (t.description ?? '').toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) {
        switch (_sort) {
          case _Sort.recent:
            return b.updatedAt.compareTo(a.updatedAt);
          case _Sort.due:
            return '${a.date}${a.startTime}'.compareTo('${b.date}${b.startTime}');
          case _Sort.priority:
            final d = (_pri[a.priority] ?? 1).compareTo(_pri[b.priority] ?? 1);
            return d != 0 ? d : a.date.compareTo(b.date);
        }
      });

    final chips = [
      ('all', 'All (${count('all')})'),
      ('todo', 'To Do'),
      ('in_progress', 'In Progress'),
      ('done', 'Completed'),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 80 + 84 + MediaQuery.paddingOf(context).bottom),
        children: stagger([
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                T('My Tasks', ts(30, w800, ls: -0.03)),
                const SizedBox(height: 4),
                Row(children: [
                  Container(
                      width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: T('$active tasks active • $doneToday completed today',
                        ts(14, w500, color: AppColors.textMuted), maxLines: 1),
                  ),
                ]),
              ]),
            ),
            CircleBtn('swap_vert',
                size: 48, bg: AppColors.lavender, fg: AppColors.primary, shadow: false, onTap: _cycleSort,
                semantics: 'Urutkan'),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: cardDeco(radius: 999),
                child: Row(children: [
                  const AppIcon('search', size: 22, color: AppColors.textSubtle),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      focusNode: _focus,
                      onChanged: (_) => setState(() {}),
                      style: ts(15, w500),
                      cursorColor: AppColors.primary,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'Search deliverables, tags, team...',
                        hintStyle: ts(15, w500, color: AppColors.textSubtle),
                      ),
                    ),
                  ),
                  if (_search.text.isNotEmpty)
                    Tap(
                      onTap: () => setState(_search.clear),
                      child: const AppIcon('close', size: 18, color: AppColors.textSubtle),
                    ),
                ]),
              ),
            ),
            const SizedBox(width: 12),
            CircleBtn('tune', size: 54, onTap: _cycleSort, semantics: 'Filter'),
          ]),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(children: [
              for (final c in chips) ...[
                Pill(c.$2,
                    bg: _filter == c.$1 ? AppColors.primary : AppColors.surface,
                    fg: _filter == c.$1 ? Colors.white : AppColors.textMuted,
                    size: 14,
                    weight: w600,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
                    onTap: () => setState(() => _filter = c.$1)),
                const SizedBox(width: 8),
              ],
            ]),
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: motion(context, kBase),
            switchInCurve: kEase,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(a), child: child),
            ),
            layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
            child: Column(
              key: ValueKey('$_filter|${_sort.name}|$q'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (list.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
                    child: T(q.isEmpty ? 'Belum ada task di sini.' : 'Tidak ada task yang cocok dengan "$q".',
                        ts(14, w500, color: AppColors.textMuted)),
                  )
                else
                  for (final (i, TaskItem t) in list.indexed) ...[
                    Reveal(
                      index: i,
                      child: TaskCard(
                        t,
                        onTap: () =>
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => TaskDetailsScreen(taskId: t.id))),
                        onToggle: () => state.toggleTaskDone(t),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
