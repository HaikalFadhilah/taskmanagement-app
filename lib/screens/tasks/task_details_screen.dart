import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';
import '../../ui/task_parts.dart';
import 'add_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskId;
  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _Comment {
  final String avatar, name, when, text;
  const _Comment(this.avatar, this.name, this.when, this.text);
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final _comment = TextEditingController();
  final List<_Comment> _comments = [
    const _Comment('assets/images/s08-06.jpg', 'Sarah Jenkins', '2h ago',
        'Added the updated tokens for the lavender background cards and verified font contrasts.'),
    const _Comment('assets/images/s08-07.jpg', 'Alex Rivera', 'Yesterday',
        'Looking great! Checking the iOS status bar padding and safe area margins on a physical device.'),
  ];

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _send() {
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    final user = AppScope.read(context).currentUser;
    setState(() {
      _comments.insert(0, _Comment(user?.avatar ?? 'assets/images/home-02.jpg', user?.name ?? 'You', 'Just now', text));
      _comment.clear();
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _addSubtask(TaskItem task) async {
    final c = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Subtask'),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'Nama subtask')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Tambah')),
        ],
      ),
    );
    if (title == null || title.isEmpty || !mounted) return;
    final state = AppScope.read(context);
    final updated = task.copyWith(
      subtasks: [...task.subtasks, Subtask(id: state.storage.newId(), title: title)],
      updatedAt: DateTime.now().toIso8601String(),
    );
    await state.saveTask(state.normalizeTask(updated));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final task = state.tasks.where((t) => t.id == widget.taskId).firstOrNull;
    if (task == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const TopBar('Task Details'),
              const SizedBox(height: 40),
              T('Task tidak ditemukan (mungkin sudah dihapus).', ts(15, w500, color: AppColors.textMuted)),
            ]),
          ),
        ),
      );
    }
    final done = task.status == 'done';
    final date = DateTime.tryParse(task.date);
    final now = DateTime.now();
    final days = date == null ? null : DateTime(date.year, date.month, date.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    final dueSub = days == null
        ? ''
        : (days == 0 ? 'Today' : days == 1 ? 'Tomorrow' : days > 0 ? 'In $days days' : '${-days} days ago');
    final mins = _dur(task);
    final doneSubs = task.subtasks.where((s) => s.done).length;
    final cat = state.categories.where((c) => c.id == task.categoryId).firstOrNull;

    final (priText, priBg, priFg) = switch (task.priority) {
      'high' => ('High Priority', AppColors.dangerSoft, AppColors.danger),
      'low' => ('Low Priority', AppColors.lavenderLow, AppColors.textMuted),
      _ => ('Medium Priority', AppColors.lavender, AppColors.primary),
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: stagger([
            TopBar('Task Details',
                right: 'edit',
                onRight: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => AddTaskScreen(editTaskId: task.id)))),
            const SizedBox(height: 20),
            // ---- hero
            Container(
              padding: const EdgeInsets.all(22),
              decoration: cardDeco(radius: AppRadius.cardLg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Pill(cat?.name ?? task.project ?? 'Task', dot: AppColors.primary)),
                  const Spacer(),
                  Pill(priText, bg: priBg, fg: priFg, icon: task.priority == 'high' ? 'priority_high' : null),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: T(task.title,
                        ts(24, w800,
                            ls: -0.03,
                            lh: 30,
                            color: done ? AppColors.textSubtle : AppColors.text,
                            deco: done ? TextDecoration.lineThrough : null)),
                  ),
                  const SizedBox(width: 14),
                  _Ring(value: done ? 1 : task.progress, label: done ? 'DONE' : (task.status == 'todo' ? 'TO DO' : 'IN PROGRESS')),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  T((task.project ?? 'FlowTask').toUpperCase(), ts(12, w800, color: AppColors.primary, ls: 0.06)),
                  const SizedBox(width: 8),
                  Container(width: 4, height: 4, decoration: const BoxDecoration(color: AppColors.outline, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  T('${task.subtasks.length} subtasks', ts(12, w700, color: AppColors.textMuted)),
                ]),
              ]),
            ),
            const SizedBox(height: 20),
            // ---- info cards
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                    child: _info('calendar_today', 'Due Date',
                        date == null ? task.date : DateFormat('MMM d, yyyy').format(date), dueSub, dot: true)),
                const SizedBox(width: 12),
                Expanded(
                    child: _info('schedule', 'Timeline', timeRange(task).replaceAll('.', ':'),
                        mins == null ? 'No time set' : '${_hours(mins)} hrs dedicated')),
              ]),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: cardDeco(),
              child: Row(children: [
                if (task.assignees.isNotEmpty) ...[
                  AvatarStack(task.assignees.take(3).toList(),
                      size: 36, extra: task.assignees.length > 3 ? '+${task.assignees.length - 3}' : null, extraBg: AppColors.lavender),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    T('${task.assignees.length} Collaborators', ts(15, w800)),
                    const SizedBox(height: 2),
                    T('${cat?.name ?? 'Core'} Team', ts(12, w500, color: AppColors.textMuted)),
                  ]),
                ),
                CircleBtn('person_add',
                    size: 40,
                    iconSize: 20,
                    bg: AppColors.lavender,
                    fg: AppColors.primary,
                    shadow: false,
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => AddTaskScreen(editTaskId: task.id)))),
              ]),
            ),
            const SizedBox(height: 20),
            const SectionHeader('Description'),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: cardDeco(),
              child: T((task.description ?? '').isEmpty ? 'Belum ada deskripsi.' : task.description!,
                  ts(14, w500, color: AppColors.textMuted, lh: 22)),
            ),
            const SizedBox(height: 20),
            SectionHeader('Subtasks',
                badge: '${task.subtasks.length}',
                trailing: Pill('$doneSubs of ${task.subtasks.length} done', icon: 'checklist')),
            const SizedBox(height: 20),
            ProgressTrack(task.progress),
            const SizedBox(height: 20),
            for (var i = 0; i < task.subtasks.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _subRow(task, task.subtasks[i], i),
            ],
            const SizedBox(height: 20),
            Tap(
              onTap: () => _addSubtask(task),
              child: Container(
                height: 50,
                decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(18)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const AppIcon('add_circle', size: 20, color: AppColors.primary),
                  const SizedBox(width: 8),
                  T('Add New Subtask', ts(14, w700, color: AppColors.primary)),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            SectionHeader('Attachments',
                badge: '2',
                trailing: Tap(
                  onTap: () => comingSoon(context, 'Upload lampiran'),
                  child: Row(children: [
                    const AppIcon('upload_file', size: 18, color: AppColors.primary),
                    const SizedBox(width: 4),
                    T('Upload', ts(14, w700, color: AppColors.primary)),
                  ]),
                )),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: _file('FlowTask_v2.fig', '14.2 MB', 'FIG', AppColors.lavender, AppColors.primary, 'draw')),
              const SizedBox(width: 12),
              Expanded(
                  child: _file('Design_Specs.pdf', '3.8 MB', 'PDF', AppColors.dangerSoft, AppColors.danger, 'description')),
            ]),
            const SizedBox(height: 20),
            SectionHeader('Activity', badge: '${_comments.length}', action: 'View all', onAction: () {}),
            const SizedBox(height: 20),
            for (final c in _comments) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(radius: 22),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Avatar(c.avatar, size: 40, ring: false),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: T(c.name, ts(15, w800), maxLines: 1)),
                        T(c.when, ts(12, w500, color: AppColors.textSubtle)),
                      ]),
                      const SizedBox(height: 4),
                      T(c.text, ts(14, w500, color: AppColors.textMuted, lh: 21)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
            ],
            Container(
              height: 56,
              padding: const EdgeInsets.fromLTRB(20, 6, 6, 6),
              decoration: cardDeco(radius: 999),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _comment,
                    style: ts(14, w500),
                    cursorColor: AppColors.primary,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: 'Write a comment or update...',
                      hintStyle: ts(14, w500, color: AppColors.textSubtle),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CircleBtn('send', size: 44, iconSize: 20, bg: AppColors.primary, fg: Colors.white, shadow: false, onTap: _send),
              ]),
            ),
            const SizedBox(height: 28),
            Row(children: [
              SizedBox(
                width: 120,
                child: OutlineButtonX('Edit',
                    icon: 'edit',
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => AddTaskScreen(editTaskId: task.id)))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(done ? 'Mark as Not Done' : 'Mark as Complete',
                    icon: false, onTap: () => state.toggleTaskDone(task)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  int? _dur(TaskItem t) {
    int? m(String? s) {
      if (s == null) return null;
      final p = s.split(':');
      return (int.tryParse(p[0]) ?? 0) * 60 + (p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
    }

    final a = m(t.startTime), b = m(t.endTime);
    return a == null || b == null || b <= a ? null : b - a;
  }

  String _hours(int mins) {
    final h = mins / 60;
    return h == h.roundToDouble() ? '${h.toInt()}' : h.toStringAsFixed(1);
  }

  Widget _info(String icon, String label, String value, String sub, {bool dot = false}) => Container(
        padding: const EdgeInsets.all(18),
        decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            AppIcon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            T(label, ts(13, w700, color: AppColors.primary)),
          ]),
          const SizedBox(height: 8),
          T(value, ts(18, w800, ls: -0.02), maxLines: 1),
          const SizedBox(height: 8),
          Row(children: [
            if (dot) ...[
              Container(width: 5, height: 5, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
              const SizedBox(width: 5),
            ],
            Flexible(child: T(sub, ts(12, w500, color: AppColors.textMuted), maxLines: 1)),
          ]),
        ]),
      );

  Widget _subRow(TaskItem task, Subtask s, int i) {
    final state = AppScope.read(context);
    final avatar = task.assignees.isEmpty ? null : task.assignees[i % task.assignees.length];
    return Tap(
      onTap: () => state.toggleSubtask(task, s.id),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
        decoration: cardDeco(radius: 20),
        child: Row(children: [
          RoundCheck(s.done, size: 24, outlined: true, onTap: () => state.toggleSubtask(task, s.id)),
          const SizedBox(width: 8),
          Expanded(
            child: T(
                s.title,
                ts(14, w600,
                    color: s.done ? AppColors.textSubtle : AppColors.text,
                    deco: s.done ? TextDecoration.lineThrough : null),
                maxLines: 1),
          ),
          const SizedBox(width: 12),
          if (s.done)
            T('Done', ts(12, w600, color: AppColors.textSubtle))
          else if (avatar != null)
            Avatar(avatar, size: 24, ring: false),
        ]),
      ),
    );
  }

  Widget _file(String name, String size, String kind, Color bg, Color fg, String icon) => Container(
        padding: const EdgeInsets.all(12),
        decoration: cardDeco(radius: 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 96,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
            child: Stack(children: [
              Center(child: AppIcon(icon, size: 34, color: fg)),
              Positioned(
                left: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(999)),
                  child: T(kind, ts(10, w800, color: fg)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              T(name, ts(13, w700), maxLines: 1),
              const SizedBox(height: 2),
              T(size, ts(12, w500, color: AppColors.textMuted)),
            ]),
          ),
        ]),
      );
}

class _Ring extends StatelessWidget {
  final double value;
  final String label;
  const _Ring({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: motion(context, const Duration(milliseconds: 800)),
        curve: kEase,
        builder: (context, v, _) => SizedBox(
          width: 92,
          height: 92,
          child: CustomPaint(
            painter: _RingPainter(v),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                T('${(v * 100).round()}%', ts(20, w800)),
                T(label, ts(8, w800, color: AppColors.primary, ls: 0.06)),
              ]),
            ),
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  final double value;
  _RingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.1; // inner radius 0.8 of outer
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final track = Paint()
      ..color = AppColors.lavender
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(r, 0, math.pi * 2, false, track);
    if (value > 0) {
      final p = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * value.clamp(0, 1), false, p);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value;
}
