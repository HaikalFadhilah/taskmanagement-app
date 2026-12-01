import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';
import '../../ui/task_parts.dart';
import '../tasks/task_details_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selected;
  late final DateTime _today;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _today = DateTime(n.year, n.month, n.day);
    _selected = _today;
  }

  int _min(String? hm) {
    final p = (hm ?? '0:0').split(':');
    return (int.tryParse(p[0]) ?? 0) * 60 + (p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
  }

  String _hm(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}.${(m % 60).toString().padLeft(2, '0')}';

  void _pickMonth(int offset) {
    final m = DateTime(_selected.year, _selected.month + offset, 1);
    final last = DateTime(m.year, m.month + 1, 0).day;
    setState(() => _selected = DateTime(m.year, m.month, _selected.day.clamp(1, last)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final key = DateFormat('yyyy-MM-dd').format(_selected);
    final events = state.tasks.where((t) => t.date == key && t.startTime != null).toList()
      ..sort((a, b) => _min(a.startTime).compareTo(_min(b.startTime)));
    final isToday = sameDay(_selected, _today);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 80 + 84 + MediaQuery.paddingOf(context).bottom),
        children: stagger([
          TopBar('Calendar Task',
              subtitle: DateFormat('MMMM yyyy').format(_selected),
              left: 'arrow_back',
              onLeft: () => setState(() => _selected = _today),
              right: 'search',
              onRight: () => comingSoon(context, 'Pencarian kalender')),
          const SizedBox(height: 22),
          _months(),
          const SizedBox(height: 22),
          _week(),
          const SizedBox(height: 22),
          Row(children: [
            T('Timeline', ts(20, w800, ls: -0.02)),
            const SizedBox(width: 10),
            Pill('${events.length} ${events.length == 1 ? 'Task' : 'Tasks'}${isToday ? ' Today' : ''}',
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10)),
            const Spacer(),
            Tap(
              onTap: () => comingSoon(context, 'Focus Mode'),
              child: Row(children: [
                T('Focus Mode', ts(14, w700, color: AppColors.primary)),
                const SizedBox(width: 6),
                const AppIcon('tune', size: 18, color: AppColors.primary),
              ]),
            ),
          ]),
          const SizedBox(height: 22),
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
              key: ValueKey(key),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _timeline(context, events),
            ),
          ),
        ]),
      ),
    );
  }

  // ---------------------------------------------------------------- months
  Widget _months() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final off in [-3, -2, -1, 0, 1])
          () {
            final m = DateTime(_selected.year, _selected.month + off, 1);
            if (off == 0) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 18),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: AppShadow.soft,
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  T(DateFormat('MMMM').format(m), ts(14, w700, color: Colors.white)),
                  const SizedBox(width: 8),
                  Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(color: Color(0xFF53E16F), shape: BoxShape.circle)),
                ]),
              );
            }
            return Tap(
              onTap: () => _pickMonth(off),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: T(DateFormat('MMM').format(m), ts(14, w600, color: AppColors.textSubtle)),
              ),
            );
          }(),
      ],
    );
  }

  // ---------------------------------------------------------------- week strip
  Widget _week() {
    final start = _selected.subtract(Duration(days: _selected.weekday % 7)); // Sunday
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: cardDeco(radius: AppRadius.cardLg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 7; i++)
            () {
              final d = start.add(Duration(days: i));
              final sel = sameDay(d, _selected);
              final today = sameDay(d, _today);
              return Semantics(
                button: true,
                selected: sel,
                label: DateFormat('EEEE d MMMM').format(d),
                child: Tap(
                  onTap: () => setState(() => _selected = d),
                  child: Column(children: [
                    T(DateFormat('EEE').format(d),
                        ts(13, sel || today ? w700 : w600,
                            color: sel ? AppColors.primary : (today ? AppColors.text : AppColors.textSubtle))),
                    const SizedBox(height: 8),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: sel ? AppColors.primary : (today ? AppColors.text : Colors.transparent),
                        shape: BoxShape.circle,
                        boxShadow: sel ? AppShadow.fab : null,
                      ),
                      alignment: Alignment.center,
                      child: T('${d.day}', ts(19, w700, color: sel || today ? Colors.white : AppColors.textMuted)),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: today && !sel ? AppColors.primarySoft : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ]),
                ),
              );
            }(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- timeline
  List<Widget> _timeline(BuildContext context, List<TaskItem> events) {
    if (events.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
          child: T('Tidak ada task terjadwal di tanggal ini.', ts(14, w500, color: AppColors.textMuted)),
        ),
      ];
    }
    final firstH = _min(events.first.startTime) ~/ 60;
    final lastEnd = events.map((e) => _min(e.endTime ?? e.startTime) + (e.endTime == null ? 60 : 0)).reduce((a, b) => a > b ? a : b);
    final lastH = (lastEnd + 59) ~/ 60;
    final now = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    final upNext = sameDay(_selected, _today)
        ? events.where((e) => e.status != 'done' && _min(e.startTime) >= nowMin).firstOrNull
        : null;

    final rows = <Widget>[];
    for (var h = firstH; h <= lastH; h++) {
      final starting = events.where((e) => _min(e.startTime) ~/ 60 == h).toList();
      if (starting.isEmpty) {
        rows.add(_gapRow(h, note: h == lastH ? 'End of scheduled blocks' : null));
      } else {
        for (var i = 0; i < starting.length; i++) {
          rows.add(_eventRow(context, starting[i], h, showTime: i == 0, upNext: identical(starting[i], upNext)));
        }
      }
      rows.add(const SizedBox(height: 14));
    }
    final freeEnd = 18 * 60;
    if (lastEnd < freeEnd) {
      final hours = (freeEnd - lastEnd) / 60;
      rows.addAll([
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
          child: Row(children: [
            const CircleBtn('bolt', bg: AppColors.surface, fg: AppColors.primary, shadow: false),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                T('${_hm(lastEnd)} - ${_hm(freeEnd)} Open Window', ts(14, w800), maxLines: 1),
                const SizedBox(height: 2),
                T('${hours == hours.roundToDouble() ? hours.toInt() : hours.toStringAsFixed(1)} hours of deep focus available',
                    ts(12, w500, color: AppColors.textMuted)),
              ]),
            ),
            const SizedBox(width: 12),
            Pill('Plan Focus',
                size: 13,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                onTap: () => comingSoon(context, 'Plan Focus')),
          ]),
        ),
      ]);
    }
    return rows;
  }

  Widget _timeLabel(int h, {bool strong = true}) => SizedBox(
        width: 52,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          T('${h.toString().padLeft(2, '0')}.00', ts(14, strong ? w800 : w600, color: strong ? AppColors.text : AppColors.textSubtle)),
          if (strong) T(h < 12 ? 'AM' : 'PM', ts(11, w600, color: AppColors.textSubtle)),
        ]),
      );

  Widget _gapRow(int h, {String? note}) => Row(children: [
        _timeLabel(h, strong: false),
        const SizedBox(width: 10),
        Container(width: 9, height: 9, decoration: const BoxDecoration(color: AppColors.lavenderStrong, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: AppColors.lavenderStrong)),
        if (note != null) ...[const SizedBox(width: 10), T(note, ts(12, w500, color: AppColors.textSubtle))],
      ]);

  Widget _eventRow(BuildContext context, TaskItem t, int h, {required bool showTime, required bool upNext}) {
    final state = AppScope.read(context);
    final done = t.status == 'done';
    final meeting = t.categoryId == 'cat_meeting';
    final chip = t.project ?? 'Task';
    Widget footer;
    if (upNext) {
      footer = const Pill('Up Next',
          bg: AppColors.surface, dot: AppColors.primary, padding: EdgeInsets.symmetric(vertical: 5, horizontal: 12));
    } else if (meeting && !done) {
      footer = const Pill('Google Meet',
          bg: AppColors.surface,
          fg: AppColors.textMuted,
          icon: 'videocam',
          padding: EdgeInsets.symmetric(vertical: 5, horizontal: 12));
    } else {
      footer = Tap(
        onTap: () => state.toggleTaskDone(t),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: done ? AppColors.success : AppColors.surface, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: AppIcon(done ? 'check' : 'task_alt', size: 20, color: done ? Colors.white : AppColors.textMuted),
        ),
      );
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      showTime ? _timeLabel(h) : const SizedBox(width: 52),
      const SizedBox(width: 10),
      Expanded(
        child: Tap(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TaskDetailsScreen(taskId: t.id))),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDeco(color: AppColors.lavender, shadow: false),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Pill(chip,
                      bg: upNext ? AppColors.primaryDark : AppColors.surface,
                      fg: upNext ? Colors.white : AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10)),
                ),
                const SizedBox(width: 8),
                const Spacer(),
                const AppIcon('schedule', size: 15, color: AppColors.primary),
                const SizedBox(width: 4),
                T(timeRange(t), ts(12, w700, color: AppColors.textMuted)),
              ]),
              const SizedBox(height: 10),
              T(t.title,
                  ts(17, w800,
                      ls: -0.02,
                      color: done ? AppColors.textSubtle : AppColors.text,
                      deco: done ? TextDecoration.lineThrough : null)),
              if ((t.description ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                T(t.description!, ts(13, w500, color: AppColors.textMuted), maxLines: 1),
              ],
              const SizedBox(height: 14),
              Row(children: [
                AvatarStack(t.assignees.take(2).toList(),
                    size: 30, extra: extraCount(t.assignees, 2), extraBg: AppColors.lavender),
                const Spacer(),
                footer,
              ]),
            ]),
          ),
        ),
      ),
    ]);
  }
}
