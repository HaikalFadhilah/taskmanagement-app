import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar_stack.dart';
import '../tasks/task_details_screen.dart';

class CalendarScreen extends StatefulWidget {
  final VoidCallback onAdd;
  const CalendarScreen({super.key, required this.onAdd});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedDate;
  late DateTime _monthAnchor;
  final ScrollController _monthCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _monthAnchor = DateTime(now.year, now.month);
  }

  @override
  void dispose() {
    _monthCtrl.dispose();
    super.dispose();
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<DateTime> get _weekDays {
    // Show 7-day window centered around selected date, clamped to keep context.
    final start = _selectedDate.subtract(const Duration(days: 3));
    return List.generate(7, (i) => DateTime(start.year, start.month, start.day + i));
  }

  List<DateTime> get _months {
    final base = DateTime(_today.year, _today.month);
    return List.generate(12, (i) => DateTime(base.year, base.month - 4 + i));
  }

  void _selectMonth(DateTime month) {
    setState(() {
      _monthAnchor = DateTime(month.year, month.month);
      final day = _selectedDate.day;
      final last = DateTime(month.year, month.month + 1, 0).day;
      _selectedDate = DateTime(month.year, month.month, day.clamp(1, last));
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final selectedKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final tasks = state.tasks.where((t) => t.date == selectedKey).toList()
      ..sort((a, b) => (a.startTime ?? '99:99').compareTo(b.startTime ?? '99:99'));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          _header(),
          const SizedBox(height: 16),
          _monthSelector(),
          const SizedBox(height: 16),
          _dateStrip(),
          const SizedBox(height: 20),
          _timelineHeader(tasks.length),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            _emptyTimeline()
          else
            _timeline(tasks),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Calendar Task',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('MMMM yyyy').format(_selectedDate),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.lavender,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 22),
        ),
      ],
    );
  }

  Widget _monthSelector() {
    final months = _months;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        controller: _monthCtrl,
        scrollDirection: Axis.horizontal,
        itemCount: months.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final m = months[i];
          final selected = m.year == _monthAnchor.year && m.month == _monthAnchor.month;
          return GestureDetector(
            onTap: () => _selectMonth(m),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryDark : Colors.transparent,
                borderRadius: BorderRadius.circular(99),
                boxShadow: selected ? AppShadow.soft : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('MMM').format(m),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.textSubtle,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dateStrip() {
    final days = _weekDays;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppShadow.card,
      ),
      child: Row(
        children: days.map((d) {
          final isToday = _sameDay(d, _today);
          final isSelected = _sameDay(d, _selectedDate);
          final inMonth = d.month == _monthAnchor.month && d.year == _monthAnchor.year;
          final bg = isSelected
              ? AppColors.primary
              : isToday
                  ? AppColors.text
                  : Colors.transparent;
          final fg = (isSelected || isToday) ? Colors.white : AppColors.textSubtle;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                _selectedDate = DateTime(d.year, d.month, d.day);
                _monthAnchor = DateTime(d.year, d.month);
              }),
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  Text(
                    DateFormat('E').format(d),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.primary
                          : (inMonth ? AppColors.textSubtle : AppColors.outline),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: bg,
                      shape: BoxShape.circle,
                      boxShadow: isSelected ? AppShadow.fab : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${d.day}',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: inMonth ? fg : fg.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isToday ? AppColors.primarySoft : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _timelineHeader(int count) {
    return Row(
      children: [
        const Text(
          'Timeline',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.4),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(99)),
          child: Text(
            '$count Task${count == 1 ? '' : 's'} Today',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _emptyTimeline() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.lavenderLow, borderRadius: BorderRadius.circular(24)),
      child: const Column(
        children: [
          Icon(Icons.event_available_outlined, color: AppColors.textSubtle, size: 32),
          SizedBox(height: 8),
          Text('Tidak ada task di tanggal ini', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Text('Pilih tanggal lain atau tambah task baru.', style: TextStyle(color: AppColors.textSubtle, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _timeline(List<TaskItem> tasks) {
    // Build hour slots from min to max hour of tasks, showing gaps as lines.
    final hours = <int>{};
    for (final t in tasks) {
      final h = _parseHour(t.startTime);
      hours.add(h);
      final endH = _parseHour(t.endTime);
      if (endH != h) hours.add(endH);
    }
    final minH = hours.reduce((a, b) => a < b ? a : b);
    final maxH = hours.reduce((a, b) => a > b ? a : b);
    final startHour = minH.clamp(0, 23);
    final endHour = (maxH + 1).clamp(startHour + 1, 24);

    final byHour = <int, List<TaskItem>>{};
    for (final t in tasks) {
      final h = _parseHour(t.startTime);
      byHour.putIfAbsent(h, () => []).add(t);
    }

    final children = <Widget>[];
    for (int h = startHour; h <= endHour; h++) {
      final slotTasks = byHour[h] ?? const <TaskItem>[];
      if (slotTasks.isNotEmpty) {
        for (int i = 0; i < slotTasks.length; i++) {
          children.add(_taskSlot(h, slotTasks[i], showHour: i == 0));
          if (i != slotTasks.length - 1) {
            children.add(const SizedBox(height: 10));
          }
        }
      } else {
        children.add(_emptySlot(h));
      }
      if (h != endHour) children.add(const SizedBox(height: 10));
    }
    return Column(children: children);
  }

  int _parseHour(String? hm) {
    if (hm == null || !hm.contains(':')) return 9;
    return int.tryParse(hm.split(':').first) ?? 9;
  }

  String _hourLabel(int h) {
    final dt = DateTime(2000, 1, 1, h);
    return DateFormat('HH.00').format(dt);
  }

  String _ampm(int h) => h < 12 ? 'AM' : 'PM';

  Widget _emptySlot(int hour) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 52,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _hourLabel(hour),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textSubtle),
              ),
            ],
          ),
        ),
        Container(width: 9, height: 9, decoration: const BoxDecoration(color: AppColors.lavenderStrong, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: AppColors.lavenderStrong)),
      ],
    );
  }

  Widget _taskSlot(int hour, TaskItem task, {required bool showHour}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _hourLabel(hour),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: showHour ? AppColors.textMuted : AppColors.textSubtle,
                  ),
                ),
                Text(
                  _ampm(hour),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSubtle),
                ),
              ],
            ),
          ),
        ),
        Expanded(child: _TaskTimelineCard(task: task)),
      ],
    );
  }
}

class _TaskTimelineCard extends StatelessWidget {
  final TaskItem task;
  const _TaskTimelineCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final done = task.status == 'done';
    final tint = task.status == 'in_progress' ? AppColors.lavender : AppColors.surface;
    final time = _timeRange(task);

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TaskDetailsScreen(taskId: task.id)),
      ),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(24),
          boxShadow: tint == AppColors.surface ? AppShadow.card : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (task.project != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: task.status == 'in_progress' ? AppColors.primaryDark : AppColors.lavenderLow,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      task.project!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: task.status == 'in_progress' ? Colors.white : AppColors.primary,
                      ),
                    ),
                  ),
                const Spacer(),
                const Icon(Icons.schedule_rounded, size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  time,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: done ? AppColors.textSubtle : AppColors.text,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                task.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                AvatarStack(avatars: task.assignees, size: 28, maxVisible: 3),
                const Spacer(),
                GestureDetector(
                  onTap: () => state.toggleTaskDone(task),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: done ? AppColors.success : AppColors.surface,
                      shape: BoxShape.circle,
                      border: done ? null : Border.all(color: AppColors.outline.withValues(alpha: 0.4)),
                    ),
                    child: Icon(
                      done ? Icons.check_rounded : Icons.check_circle_outline_rounded,
                      size: 18,
                      color: done ? Colors.white : AppColors.textSubtle,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _timeRange(TaskItem t) {
    if (t.startTime != null && t.endTime != null) return '${t.startTime} - ${t.endTime}';
    if (t.startTime != null) return t.startTime!;
    if (t.endTime != null) return t.endTime!;
    return 'All day';
  }
}
