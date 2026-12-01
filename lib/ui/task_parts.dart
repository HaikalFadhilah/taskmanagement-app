// Task-specific pieces: Ongoing card, Today row, Task card, bottom nav.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'kit.dart';
import 'motion.dart';

// ------------------------------------------------------------------ formatting
DateTime? taskDate(TaskItem t) => DateTime.tryParse(t.date);

DateTime _at(DateTime d, String? hm) {
  final p = (hm ?? '00:00').split(':');
  return DateTime(d.year, d.month, d.day, int.tryParse(p[0]) ?? 0, p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
}

/// "10.00 - 11.00" (dot style used in the design).
String timeRange(TaskItem t) {
  String f(String? s) => (s ?? '').replaceAll(':', '.');
  if (t.startTime == null) return 'All day';
  if (t.endTime == null) return f(t.startTime);
  return '${f(t.startTime)} - ${f(t.endTime)}';
}

/// "Oct 24, 10:00"
String dueShort(TaskItem t) {
  final d = taskDate(t);
  if (d == null) return t.date;
  return DateFormat('MMM d, HH:mm').format(_at(d, t.startTime));
}

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Due chip text for Task Card: "Today, 5:30 PM" / "Oct 28, 2024" / "Yesterday, 4:15 PM".
String dueLabel(TaskItem t) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime? when = t.status == 'done' && t.completedAt != null ? DateTime.tryParse(t.completedAt!) : null;
  when ??= taskDate(t) == null ? null : _at(taskDate(t)!, t.endTime ?? t.startTime);
  if (when == null) return t.date;
  final day = DateTime(when.year, when.month, when.day);
  final time = DateFormat('h:mm a').format(when);
  if (day == today) return 'Today, $time';
  if (day == today.subtract(const Duration(days: 1))) return 'Yesterday, $time';
  if (day == today.add(const Duration(days: 1))) return 'Tomorrow, $time';
  return DateFormat('MMM dd, yyyy').format(when);
}

String? extraCount(List<String> a, int shown) => a.length > shown ? '+${a.length - shown}' : null;

// ------------------------------------------------------------------ Ongoing card
class OngoingCard extends StatelessWidget {
  final TaskItem task;
  final bool lavender;
  final VoidCallback? onTap;
  const OngoingCard(this.task, {super.key, this.lavender = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final label = ts(12, w600, color: AppColors.textMuted);
    return Tap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDeco(color: lavender ? AppColors.lavender : AppColors.surface, shadow: !lavender),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            T(task.title, ts(14, w700, ls: -0.01, lh: 19), maxLines: 2),
            const SizedBox(height: 12),
            Row(children: [
              T('Progress', label),
              const Spacer(),
              T('${task.progressPercent}%', ts(12, w700, color: AppColors.primary)),
            ]),
            const SizedBox(height: 8),
            ProgressTrack(task.progress,
                track: lavender ? (AppColors.isDark ? AppColors.lavenderStrong : Colors.white) : AppColors.lavender),
            const SizedBox(height: 12),
            Row(children: [
              T('Team', label),
              const Spacer(),
              AvatarStack(task.assignees.take(2).toList(), extra: extraCount(task.assignees, 2)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              AppIcon('calendar_today', size: 16, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Expanded(child: T(dueShort(task), ts(12, w700), maxLines: 1)),
            ]),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Today row
class TodayRow extends StatelessWidget {
  final TaskItem task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  const TodayRow(this.task, {super.key, this.onTap, this.onToggle});

  @override
  Widget build(BuildContext context) {
    final done = task.status == 'done';
    return Tap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
        decoration: cardDeco(radius: 22),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              T(task.title,
                  ts(15, w700,
                      color: done ? AppColors.textSubtle : AppColors.text,
                      deco: done ? TextDecoration.lineThrough : null),
                  maxLines: 1),
              const SizedBox(height: 8),
              Row(children: [
                AppIcon('schedule', size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                T(timeRange(task), ts(14, w500, color: AppColors.textMuted)),
                if (task.project != null) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                      decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(999)),
                      child: T(task.project!, ts(13, w700, color: AppColors.primary), maxLines: 1),
                    ),
                  ),
                ],
              ]),
            ]),
          ),
          const SizedBox(width: 8),
          RoundCheck(done, onTap: onToggle),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ Task card (My Tasks)
class _PriStyle {
  final Color stripe, chipBg, chipFg, dueBg, dueFg;
  final String chip, dueIcon;
  final Color? dot;
  final String? chipIcon;
  const _PriStyle(this.stripe, this.chip, this.chipBg, this.chipFg, this.dueIcon, this.dueBg, this.dueFg,
      {this.dot, this.chipIcon});
}

_PriStyle _style(TaskItem t) {
  if (t.status == 'done') {
    return _PriStyle(AppColors.success, 'Completed', AppColors.lavenderLow, AppColors.textMuted, 'done_all',
        AppColors.lavenderLow, AppColors.textMuted,
        chipIcon: 'check_circle');
  }
  switch (t.priority) {
    case 'high':
      return _PriStyle(AppColors.danger, 'High Priority', AppColors.dangerSoft, AppColors.danger, 'schedule',
          AppColors.dangerSoft, AppColors.danger,
          dot: AppColors.danger);
    case 'low':
      return _PriStyle(AppColors.priorityLow, 'Low Priority', AppColors.lavenderLow, AppColors.textMuted,
          'calendar_today', AppColors.lavenderLow, AppColors.textMuted);
    default:
      return _PriStyle(AppColors.primary, 'Medium Priority', AppColors.lavender, AppColors.primary,
          'calendar_today', AppColors.lavenderLow, AppColors.textMuted);
  }
}

class TaskCard extends StatelessWidget {
  final TaskItem task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  const TaskCard(this.task, {super.key, this.onTap, this.onToggle});

  @override
  Widget build(BuildContext context) {
    final st = _style(task);
    final done = task.status == 'done';
    final desc = (task.description ?? '').trim();
    final subtitle = desc.isNotEmpty
        ? desc
        : (task.subtasks.isNotEmpty
            ? '${task.subtasks.where((s) => s.done).length} of ${task.subtasks.length} subtasks completed'
            : '');
    return Tap(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: AppShadow.card,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            decoration: BoxDecoration(border: Border(left: BorderSide(color: st.stripe, width: 5))),
            padding: const EdgeInsets.fromLTRB(18, 18, 20, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Pill(st.chip, bg: st.chipBg, fg: st.chipFg, dot: st.dot, icon: st.chipIcon),
                if (task.project != null) ...[
                  const SizedBox(width: 8),
                  Flexible(child: Pill(task.project!, bg: AppColors.lavender, fg: AppColors.primary)),
                ],
                const Spacer(),
                RoundCheck(done, onTap: onToggle),
              ]),
              const SizedBox(height: 12),
              T(task.title,
                  ts(17, w800,
                      ls: -0.02,
                      lh: 21,
                      color: done ? AppColors.textSubtle : AppColors.text,
                      deco: done ? TextDecoration.lineThrough : null),
                  maxLines: 1),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                T(subtitle, ts(13, w500, color: AppColors.textMuted, lh: 17), maxLines: 2),
              ],
              const SizedBox(height: 12),
              Row(children: [
                T(done ? 'Completed' : 'Progress', ts(12, w700, color: AppColors.textMuted)),
                const Spacer(),
                T('${task.progressPercent}%', ts(12, w700, color: done ? AppColors.success : AppColors.primary)),
              ]),
              const SizedBox(height: 8),
              ProgressTrack(done ? 1 : task.progress, color: done ? AppColors.success : null),
              const SizedBox(height: 12),
              Row(children: [
                // The chip takes the room it needs; the avatars take the rest.
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
                  decoration: BoxDecoration(color: st.dueBg, borderRadius: BorderRadius.circular(999)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    AppIcon(st.dueIcon, size: 16, color: st.dueFg),
                    const SizedBox(width: 6),
                    T(dueLabel(task), ts(13, w700, color: st.dueFg), maxLines: 1),
                  ]),
                ),
                const Spacer(),
                AvatarStack(task.assignees.take(2).toList(),
                    size: 30, extra: extraCount(task.assignees, 2), extraBg: AppColors.lavender),
                const SizedBox(width: 6),
                AppIcon('chevron_right', size: 20, color: AppColors.textSubtle),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ bottom nav
class AppBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const AppBottomNav({super.key, required this.index, required this.onTap});

  static const _tabs = [
    ('Home', 'home'),
    ('Calendar', 'calendar_today'),
    ('Tasks', 'content_paste'),
    ('Profile', 'person'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 20 + (bottomInset > 20 ? bottomInset - 20 : 0)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: AppShadow.nav,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Semantics(
              selected: i == index,
              button: true,
              label: _tabs[i].$1,
              child: Tap(
                onTap: () => onTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: SizedBox(
                    height: 52,
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: i == index ? AppColors.primary : AppColors.textSubtle),
                      duration: motion(context, kBase),
                      curve: kEase,
                      builder: (context, color, _) => Column(mainAxisSize: MainAxisSize.min, children: [
                        AnimatedScale(
                          scale: i == index ? 1.08 : 1,
                          duration: motion(context, kBase),
                          curve: kEase,
                          child: AppIcon(_tabs[i].$2, color: color!),
                        ),
                        const SizedBox(height: 4),
                        T(_tabs[i].$1, ts(12, i == index ? w700 : w600, color: color)),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: motion(context, kBase),
                          curve: kEase,
                          width: i == index ? 20 : 0,
                          height: 3,
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(999)),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
