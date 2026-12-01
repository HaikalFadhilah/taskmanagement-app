import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar_stack.dart';
import '../../widgets/progress_bar.dart';
import 'add_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskId;
  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final _comment = TextEditingController();
  @override
  void dispose() { _comment.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final task = state.tasks.where((t) => t.id == widget.taskId).cast<TaskItem?>().firstOrNull;
    if (task == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => Navigator.pop(context))),
        body: const Center(child: Text('Task tidak ditemukan')),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  _circleBtn(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
                  const Expanded(child: Center(child: Text('Task Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text)))),
                  _circleBtn(Icons.edit_outlined, () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTaskScreen(editTaskId: task.id)))),
                  const SizedBox(width: 8),
                  _circleBtn(Icons.delete_outline_rounded, () => _confirmDelete(context, state, task), color: AppColors.danger, bg: AppColors.dangerSoft),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                children: [
                  _hero(task),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _infoCard(Icons.calendar_today_rounded, 'Due Date', _dateText(task.date), _dueHint(task.date))),
                      const SizedBox(width: 12),
                      Expanded(child: _infoCard(Icons.schedule_rounded, 'Timeline', _timeText(task), _duration(task))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _collaborators(task),
                  const SizedBox(height: 20),
                  _section('Description'),
                  const SizedBox(height: 8),
                  _card(child: Text(task.description?.isNotEmpty == true ? task.description! : 'No description', style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textMuted, fontWeight: FontWeight.w500))),
                  const SizedBox(height: 20),
                  _subtasks(context, state, task),
                  const SizedBox(height: 20),
                  _section('Attachments'),
                  const SizedBox(height: 8),
                  _card(child: const Row(children: [Icon(Icons.attach_file_rounded, color: AppColors.textSubtle), SizedBox(width: 8), Expanded(child: Text('Belum ada lampiran (dummy)', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w500)))])),
                  const SizedBox(height: 20),
                  _section('Activity'),
                  const SizedBox(height: 8),
                  _card(child: const Text('Activity log akan muncul di sini (dummy).', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w500))),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.95), boxShadow: AppShadow.nav),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTaskScreen(editTaskId: task.id))),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size.fromHeight(56),
                        side: const BorderSide(color: AppColors.lavenderStrong, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: AppColors.gradientPrimary, borderRadius: BorderRadius.circular(99), boxShadow: AppShadow.fab),
                      child: ElevatedButton(
                        onPressed: () async {
                          if (task.status != 'done') await state.toggleTaskDone(task);
                          if (context.mounted) Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent, shadowColor: Colors.transparent, foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        child: Text(task.status == 'done' ? 'Completed' : 'Mark as Complete'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap, {Color? color, Color? bg}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: bg ?? AppColors.lavender, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: color ?? AppColors.primary),
      ),
    );
  }

  Widget _hero(TaskItem task) {
    final p = task.priority;
    final isHigh = p == 'high';
    final chipBg = isHigh ? AppColors.dangerSoft : AppColors.lavender;
    final chipFg = isHigh ? AppColors.danger : AppColors.primary;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(28), boxShadow: AppShadow.card),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _chip(task.project ?? 'Task', AppColors.lavender, AppColors.primary),
                  _chip('${p[0].toUpperCase()}${p.substring(1)} Priority', chipBg, chipFg),
                ]),
                const SizedBox(height: 16),
                Text(task.title, style: const TextStyle(fontSize: 24, height: 1.25, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.7)),
                const SizedBox(height: 8),
                Text(task.status.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primarySoft, letterSpacing: 0.8)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _ring(task.progressPercent),
        ],
      ),
    );
  }

  Widget _ring(int percent) {
    final value = percent / 100.0;
    return SizedBox(
      width: 92, height: 92,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(width: 92, height: 92, child: CircularProgressIndicator(value: 1, strokeWidth: 10, color: AppColors.lavender)),
          SizedBox(width: 92, height: 92, child: CircularProgressIndicator(value: value, strokeWidth: 10, color: AppColors.primary, strokeCap: StrokeCap.round)),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$percent%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text)),
            const Text('PROGRESS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textSubtle, letterSpacing: 0.5)),
          ]),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
    );
  }

  Widget _infoCard(IconData icon, String label, String value, String sub) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.lavenderLow, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(icon, size: 18, color: AppColors.primary), const SizedBox(width: 8), Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary))]),
        const SizedBox(height: 12),
        Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text)),
        const SizedBox(height: 2),
        Text(sub, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
      ]),
    );
  }

  Widget _collaborators(TaskItem task) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), boxShadow: AppShadow.card),
      child: Row(children: [
        AvatarStack(avatars: task.assignees.isEmpty ? const ['assets/images/home-01.jpg'] : task.assignees, size: 36, maxVisible: 3),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${task.assignees.length} Collaborators', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
          const Text('Team members', style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
        ])),
        Container(width: 36, height: 36, decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle), child: const Icon(Icons.person_add_alt_1_rounded, size: 18, color: AppColors.primary)),
      ]),
    );
  }

  Widget _subtasks(BuildContext context, AppState state, TaskItem task) {
    final done = task.subtasks.where((s) => s.done).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        _section('Subtasks'),
        const SizedBox(width: 8),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(99)), child: Text('$done/${task.subtasks.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary))),
      ]),
      const SizedBox(height: 8),
      AppProgressBar(value: task.progress, height: 6),
      const SizedBox(height: 12),
      ...task.subtasks.map((s) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: () => state.toggleSubtask(task, s.id),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), boxShadow: AppShadow.card),
            child: Row(children: [
              Container(
                width: 24, height: 24,
                decoration: BoxDecoration(color: s.done ? AppColors.success : AppColors.lavenderStrong, shape: BoxShape.circle),
                child: s.done ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(s.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: s.done ? AppColors.textSubtle : AppColors.text, decoration: s.done ? TextDecoration.lineThrough : null))),
            ]),
          ),
        ),
      )),
      TextButton.icon(
        onPressed: () => _addSubtask(context, state, task),
        icon: const Icon(Icons.add_circle_outline_rounded),
        label: const Text('Add New Subtask'),
        style: TextButton.styleFrom(foregroundColor: AppColors.primary, textStyle: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    ]);
  }

  Future<void> _addSubtask(BuildContext context, AppState state, TaskItem task) async {
    final ctrl = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Subtask'),
        content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'Subtask title')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (title == null || title.isEmpty) return;
    final updated = task.copyWith(
      subtasks: [...task.subtasks, Subtask(id: state.storage.newId(), title: title)],
      updatedAt: DateTime.now().toIso8601String(),
    );
    await state.saveTask(state.normalizeTask(updated));
  }

  Future<void> _confirmDelete(BuildContext context, AppState state, TaskItem task) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus task?'),
        content: Text('Task "${task.title}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (ok == true) {
      await state.deleteTask(task.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Widget _section(String title) => Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.4));
  Widget _card({required Widget child}) => Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), boxShadow: AppShadow.card), child: child);

  String _dateText(String date) {
    final d = DateTime.tryParse(date);
    return d == null ? date : DateFormat('MMM d, yyyy').format(d);
  }

  String _dueHint(String date) {
    final d = DateTime.tryParse(date);
    if (d == null) return '';
    final now = DateTime.now();
    final diff = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff < 0) return '${diff.abs()} days ago';
    return 'In $diff days';
  }

  String _timeText(TaskItem t) {
    if (t.startTime == null && t.endTime == null) return 'Anytime';
    if (t.startTime != null && t.endTime != null) return '${t.startTime} - ${t.endTime}';
    return t.startTime ?? t.endTime!;
  }

  String _duration(TaskItem t) {
    if (t.startTime == null || t.endTime == null) return 'No time set';
    final s = _parse(t.startTime!); final e = _parse(t.endTime!);
    if (s == null || e == null) return '';
    final mins = e.difference(s).inMinutes;
    if (mins <= 0) return '';
    final h = mins ~/ 60; final m = mins % 60;
    if (h > 0 && m > 0) return '$h hrs $m min';
    if (h > 0) return '$h hrs';
    return '$m min';
  }

  DateTime? _parse(String hm) {
    final parts = hm.split(':');
    if (parts.length != 2) return null;
    return DateTime(0, 1, 1, int.tryParse(parts[0]) ?? 0, int.tryParse(parts[1]) ?? 0);
  }
}
