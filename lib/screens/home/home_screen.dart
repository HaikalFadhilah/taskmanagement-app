import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';
import '../../ui/task_parts.dart';
import '../tasks/task_details_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSeeMore;
  final VoidCallback onSeeOngoing;
  final VoidCallback onOpenSearch;
  const HomeScreen({super.key, required this.onSeeMore, required this.onSeeOngoing, required this.onOpenSearch});

  void _open(BuildContext context, TaskItem t) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => TaskDetailsScreen(taskId: t.id)));

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final ongoing = state.tasks.where((t) => t.status == 'in_progress').toList()
      ..sort((a, b) => '${a.date}${a.startTime}'.compareTo('${b.date}${b.startTime}'));
    final todays = state.tasks.where((t) => t.date == today).toList()
      ..sort((a, b) => (a.startTime ?? '').compareTo(b.startTime ?? ''));
    final waiting = todays.where((t) => t.status != 'done').length;
    final cards = ongoing.take(4).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 80 + 84 + MediaQuery.paddingOf(context).bottom),
        children: stagger([
          // ---- header
          Row(children: [
            Avatar(user?.avatar ?? 'home-02.jpg', size: 48, ring: false),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                T('Hello,', ts(13, w600, color: AppColors.textMuted)),
                const SizedBox(height: 2),
                T(user?.name ?? 'User', ts(18, w800, ls: -0.02), maxLines: 1),
                const SizedBox(height: 2),
                Row(children: [
                  T('$waiting Task', ts(12, w700, color: AppColors.primary)),
                  const SizedBox(width: 4),
                  Flexible(child: T('waiting for you today', ts(12, w500, color: AppColors.textMuted), maxLines: 1)),
                ]),
              ]),
            ),
            const SizedBox(width: 12),
            CircleBtn('search', onTap: onOpenSearch, semantics: 'Cari task'),
            const SizedBox(width: 12),
            CircleBtn('notifications',
                badge: waiting > 0, onTap: () => comingSoon(context, 'Notifikasi'), semantics: 'Notifikasi'),
          ]),
          const SizedBox(height: 24),
          SectionHeader('On Going Task', action: 'See more', onAction: onSeeOngoing),
          const SizedBox(height: 24),
          if (cards.isEmpty)
            _empty('Belum ada task yang sedang dikerjakan')
          else
            for (var r = 0; r < cards.length; r += 2) ...[
              if (r > 0) const SizedBox(height: 14),
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: OngoingCard(cards[r], lavender: r % 4 == 2, onTap: () => _open(context, cards[r]))),
                  const SizedBox(width: 14),
                  Expanded(
                    child: r + 1 < cards.length
                        ? OngoingCard(cards[r + 1],
                            lavender: (r + 1) % 4 == 1, onTap: () => _open(context, cards[r + 1]))
                        : const SizedBox(),
                  ),
                ]),
              ),
            ],
          const SizedBox(height: 24),
          SectionHeader('Today Task', action: 'See more', onAction: onSeeMore),
          const SizedBox(height: 24),
          if (todays.isEmpty)
            _empty('Tidak ada task hari ini')
          else
            for (final t in todays) ...[
              TodayRow(t, onTap: () => _open(context, t), onToggle: () => state.toggleTaskDone(t)),
              const SizedBox(height: 12),
            ],
        ]),
      ),
    );
  }

  Widget _empty(String text) => Container(
        padding: const EdgeInsets.all(20),
        decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
        child: T(text, ts(14, w500, color: AppColors.textMuted)),
      );
}
