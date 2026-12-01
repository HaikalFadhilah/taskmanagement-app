import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar_stack.dart';
import '../../widgets/progress_bar.dart';
import 'task_details_screen.dart';

class MyTasksScreen extends StatefulWidget {
  final VoidCallback onAdd;
  final String initialFilter;
  final bool focusSearch;
  const MyTasksScreen({super.key, required this.onAdd, this.initialFilter = 'all', this.focusSearch = false});

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  String _filter = 'all';
  String _sort = 'due';
  String _query = '';
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  void didUpdateWidget(covariant MyTasksScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter || oldWidget.focusSearch != widget.focusSearch) {
      _filter = widget.initialFilter;
      if (widget.focusSearch) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _searchFocus.requestFocus());
      }
    }
  }

  @override
  void dispose() { _searchCtrl.dispose(); _searchFocus.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final all = state.tasks;
    final active = all.where((t) => t.status != 'done').length;
    final doneToday = all.where((t) {
      if (t.completedAt == null) return false;
      final d = DateTime.tryParse(t.completedAt!);
      if (d == null) return false;
      final n = DateTime.now();
      return d.year == n.year && d.month == n.month && d.day == n.day;
    }).length;

    bool match(TaskItem t) {
      final q = _query.trim().toLowerCase();
      final inQuery = q.isEmpty || t.title.toLowerCase().contains(q) || (t.project ?? '').toLowerCase().contains(q) || (t.categoryId ?? '').toLowerCase().contains(q);
      final inFilter = _filter == 'all' || (_filter == 'todo' && t.status == 'todo') || (_filter == 'in_progress' && t.status == 'in_progress') || (_filter == 'completed' && t.status == 'done');
      return inQuery && inFilter;
    }

    final filtered = all.where(match).toList();
    filtered.sort((a, b) {
      if (_sort == 'priority') {
        const rank = {'high': 0, 'medium': 1, 'low': 2};
        return (rank[a.priority] ?? 3).compareTo(rank[b.priority] ?? 3);
      }
      return a.date.compareTo(b.date);
    });

    int count(String f) {
      if (f == 'all') return all.length;
      if (f == 'todo') return all.where((t) => t.status == 'todo').length;
      if (f == 'in_progress') return all.where((t) => t.status == 'in_progress').length;
      return all.where((t) => t.status == 'done').length;
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('My Tasks', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.8)),
              const SizedBox(height: 4),
              Text('$active tasks active • $doneToday completed today', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
            ])),
            PopupMenuButton<String>(
              onSelected: (v) => setState(() => _sort = v),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'due', child: Text('Urutkan: Due date')),
                PopupMenuItem(value: 'priority', child: Text('Urutkan: Prioritas')),
              ],
              child: Container(width: 44, height: 44, decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle), child: const Icon(Icons.swap_vert_rounded, color: AppColors.primary)),
            ),
          ]),
          const SizedBox(height: 16),
          TextField(
            controller: _searchCtrl,
            focusNode: _searchFocus,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search deliverables, tags, team...',
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSubtle),
              filled: true,
              fillColor: AppColors.surface,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              _chip('All (${count('all')})', 'all'),
              _chip('To Do', 'todo'),
              _chip('In Progress', 'in_progress'),
              _chip('Completed', 'completed'),
            ]),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: AppColors.lavenderLow, borderRadius: BorderRadius.circular(24)), child: const Center(child: Text('Tidak ada task yang cocok.', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w500))))
          else
            ...filtered.map((t) => Padding(padding: const EdgeInsets.only(bottom: 16), child: _TaskCard(task: t))),
        ],
      ),
    );
  }

  Widget _chip(String label, String value) {
    final sel = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _filter = value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(99), boxShadow: sel ? AppShadow.soft : AppShadow.card),
          child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.textMuted)),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskItem task;
  const _TaskCard({required this.task});

  Color get stripe {
    if (task.status == 'done') return AppColors.success;
    if (task.priority == 'high') return AppColors.danger;
    if (task.priority == 'low') return AppColors.priorityLow;
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final done = task.status == 'done';
    final p = task.priority;
    final chipBg = p == 'high' ? AppColors.dangerSoft : (p == 'medium' ? AppColors.lavender : AppColors.lavenderLow);
    final chipFg = p == 'high' ? AppColors.danger : (p == 'medium' ? AppColors.primary : AppColors.textMuted);
    final date = DateTime.tryParse(task.date);
    final dateText = date == null ? task.date : DateFormat('MMM d, yyyy').format(date);

    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TaskDetailsScreen(taskId: task.id))),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), boxShadow: AppShadow.card),
        child: Stack(children: [
          Positioned(left: 0, top: 0, bottom: 0, child: Container(width: 5, decoration: BoxDecoration(color: stripe, borderRadius: const BorderRadius.horizontal(left: Radius.circular(24))))),
          Padding(
            padding: const EdgeInsets.fromLTRB(21, 16, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                _pill('${p[0].toUpperCase()}${p.substring(1)} Priority', chipBg, chipFg),
                if (task.project != null) ...[const SizedBox(width: 8), Flexible(child: _pill(task.project!, AppColors.lavenderLow, AppColors.primary))],
                const Spacer(),
                GestureDetector(
                  onTap: () => state.toggleTaskDone(task),
                  child: Container(width: 24, height: 24, decoration: BoxDecoration(color: done ? AppColors.success : AppColors.lavenderStrong, shape: BoxShape.circle), child: done ? const Icon(Icons.check, size: 14, color: Colors.white) : null),
                ),
              ]),
              const SizedBox(height: 10),
              Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: done ? AppColors.textSubtle : AppColors.text, decoration: done ? TextDecoration.lineThrough : null)),
              if (task.description?.isNotEmpty == true) ...[const SizedBox(height: 4), Text(task.description!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted))],
              const SizedBox(height: 12),
              Row(children: [const Text('Progress', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)), const Spacer(), Text('${task.progressPercent}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary))]),
              const SizedBox(height: 6),
              AppProgressBar(value: task.progress),
              const SizedBox(height: 12),
              Row(children: [
                _pill(dateText, p == 'high' ? AppColors.dangerSoft : AppColors.lavenderLow, p == 'high' ? AppColors.danger : AppColors.textMuted, icon: Icons.calendar_today_rounded),
                const Spacer(),
                AvatarStack(avatars: task.assignees, size: 24),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textSubtle, size: 20),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
        Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg))),
      ]),
    );
  }
}
