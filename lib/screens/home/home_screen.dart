import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar_stack.dart';
import '../../widgets/progress_bar.dart';
import '../tasks/task_details_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSeeMore;
  final VoidCallback onOpenSearch;
  final VoidCallback onAdd;
  const HomeScreen({super.key, required this.onSeeMore, required this.onOpenSearch, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final tasks = state.tasks;

    final ongoing = tasks.where((t) => t.status == 'in_progress').toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final todayTasks = tasks.where((t) => t.date == todayStr).toList()
      ..sort((a, b) => (a.startTime ?? '').compareTo(b.startTime ?? ''));
    final waiting = todayTasks.where((t) => t.status != 'done').length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          _header(context, user?.name ?? 'User', waiting),
          const SizedBox(height: 24),
          _sectionTitle('On Going Task', onSeeMore),
          const SizedBox(height: 12),
          if (ongoing.isEmpty)
            _emptyCard('Belum ada task yang sedang dikerjakan')
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ongoing.length > 4 ? 4 : ongoing.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (context, i) => _OngoingCard(task: ongoing[i], tint: i.isOdd),
            ),
          const SizedBox(height: 24),
          _sectionTitle('Today Task', onSeeMore),
          const SizedBox(height: 12),
          if (todayTasks.isEmpty)
            _emptyCard('Tidak ada task hari ini')
          else
            ...todayTasks.map((t) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TodayRow(task: t),
                )),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, String name, int waiting) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.lavender,
          backgroundImage: const AssetImage('assets/images/home-01.jpg'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello, $name', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.4)),
              const SizedBox(height: 2),
              Text.rich(TextSpan(children: [
                TextSpan(text: '$waiting', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                TextSpan(text: ' Task is waiting for you today', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
              ])),
            ],
          ),
        ),
        _iconBtn(Icons.search_rounded, onOpenSearch),
        const SizedBox(width: 8),
        Stack(
          children: [
            _iconBtn(Icons.notifications_none_rounded, () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifikasi segera hadir')),
              );
            }),
            Positioned(right: 10, top: 10, child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))),
          ],
        ),
      ],
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadow.soft),
        child: Icon(icon, color: AppColors.textMuted, size: 22),
      ),
    );
  }

  Widget _sectionTitle(String title, VoidCallback onTap) {
    return Row(
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.4)),
        const Spacer(),
        GestureDetector(onTap: onTap, child: const Text('See more', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary))),
      ],
    );
  }

  Widget _emptyCard(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.lavenderLow, borderRadius: BorderRadius.circular(24)),
      child: Text(text, style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w500)),
    );
  }
}

class _OngoingCard extends StatelessWidget {
  final TaskItem task;
  final bool tint;
  const _OngoingCard({required this.task, required this.tint});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(task.date);
    final dateText = date == null ? task.date : DateFormat('MMM d, HH:mm').format(DateTime(date.year, date.month, date.day, _h(task.startTime), _m(task.startTime)));
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TaskDetailsScreen(taskId: task.id))),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tint ? AppColors.lavender : AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: tint ? null : AppShadow.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Progress', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                const Spacer(),
                Text('${task.progressPercent}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 6),
            AppProgressBar(value: task.progress, trackColor: tint ? AppColors.surface : null),
            const Spacer(),
            Row(
              children: [
                const Text('Team', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                const Spacer(),
                AvatarStack(avatars: task.assignees, size: 24),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Due Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                const SizedBox(width: 4),
                Expanded(child: Text(dateText, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _h(String? t) => t == null ? 0 : int.tryParse(t.split(':').first) ?? 0;
  int _m(String? t) => t == null || !t.contains(':') ? 0 : int.tryParse(t.split(':')[1]) ?? 0;
}

class _TodayRow extends StatelessWidget {
  final TaskItem task;
  const _TodayRow({required this.task});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final done = task.status == 'done';
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TaskDetailsScreen(taskId: task.id))),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(22), boxShadow: AppShadow.card),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: done ? AppColors.textSubtle : AppColors.text, decoration: done ? TextDecoration.lineThrough : null)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(_timeRange(task), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
                      if (task.project != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(99)),
                          child: Text(task.project!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => state.toggleTaskDone(task),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: done ? AppColors.success : AppColors.lavenderStrong,
                  shape: BoxShape.circle,
                ),
                child: done ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeRange(TaskItem t) {
    if (t.startTime == null && t.endTime == null) return 'All day';
    if (t.startTime != null && t.endTime != null) return '${t.startTime}-${t.endTime}';
    return t.startTime ?? t.endTime ?? '';
  }
}
