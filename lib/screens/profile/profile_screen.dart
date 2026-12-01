import 'package:flutter/material.dart';

import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final state = AppScope.read(context);
    final c = TextEditingController(text: state.currentUser?.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(labelText: 'Nama')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Simpan')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) await state.updateProfile(name: name);
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text('Kamu harus login lagi untuk membuka task.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Log Out', style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (ok == true && context.mounted) await AppScope.read(context).logout();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final tasks = state.tasks;
    final completions = state.completions;
    final completed = completions.length;
    final inProgress = tasks.where((t) => t.status == 'in_progress').length;
    final projects = tasks.map((t) => t.project).whereType<String>().toSet().length;
    final now = DateTime.now();
    final todayKey = DateTime(now.year, now.month, now.day);
    String key(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    // reminders still to come today
    final reminders = tasks
        .where((t) => t.reminderMinutes != null && t.status != 'done' && t.date == key(todayKey))
        .length;

    // productivity over the last 7 days (oldest first), compared with the 7 before
    final week = List.filled(7, 0);
    var last = 0;
    for (final c in completions) {
      final ago = todayKey.difference(DateTime(c.year, c.month, c.day)).inDays;
      if (ago >= 0 && ago < 7) week[6 - ago]++;
      if (ago >= 7 && ago < 14) last++;
    }
    final days = [for (var i = 6; i >= 0; i--) todayKey.subtract(Duration(days: i))];
    final total = week.fold(0, (a, b) => a + b);
    final change = last == 0 ? (total > 0 ? 100 : 0) : ((total - last) * 100 / last).round();
    final dark = user?.theme == 'dark';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 40 + 84 + MediaQuery.paddingOf(context).bottom),
        children: stagger([
          // ---- profile card
          Container(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
            decoration: cardDeco(radius: 32),
            child: Stack(children: [
              Positioned(
                right: 0,
                top: 0,
                child: CircleBtn('tune',
                    size: 40, iconSize: 20, bg: AppColors.lavender, fg: AppColors.primary, shadow: false,
                    onTap: () => comingSoon(context, 'Pengaturan profil')),
              ),
              Center(
                child: Column(children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: Stack(children: [
                      Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primarySoft, width: 3),
                          image: DecorationImage(
                              image: avatarImage(user?.avatar ?? 'home-02.jpg'), fit: BoxFit.cover),
                        ),
                      ),
                      Positioned(
                        left: 80,
                        top: 78,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  T(user?.name ?? 'User', ts(22, w800, ls: -0.02), align: TextAlign.center),
                  const SizedBox(height: 12),
                  T(user?.email ?? '', ts(14, w500, color: AppColors.textMuted)),
                  const SizedBox(height: 12),
                  Pill('Edit Profile',
                      icon: 'edit',
                      size: 14,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
                      onTap: () => _editName(context)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          // ---- stats
          Row(children: [
            for (final s in [
              ('task_alt', '$completed', 'Completed'),
              ('timelapse', '$inProgress', 'In Progress'),
              ('folder_copy', '$projects', 'Projects'),
            ]) ...[
              if (s.$3 != 'Completed') const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                  decoration: cardDeco(radius: 22),
                  child: Column(children: [
                    IconTile(s.$1, size: 38, iconSize: 20),
                    const SizedBox(height: 6),
                    CountUp(int.parse(s.$2), ts(28, w800, color: AppColors.primary, ls: -0.03)),
                    const SizedBox(height: 6),
                    T(s.$3, ts(12, w600, color: AppColors.textMuted)),
                  ]),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 22),
          // ---- weekly chart
          Container(
            padding: const EdgeInsets.all(22),
            decoration: cardDeco(radius: AppRadius.cardLg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    T('Weekly Productivity', ts(18, w800, ls: -0.02)),
                    const SizedBox(height: 2),
                    T('Focus consistency index', ts(13, w500, color: AppColors.textMuted)),
                  ]),
                ),
                Pill('${change >= 0 ? '+' : ''}$change%',
                    bg: change >= 0 ? const Color(0xFFDCFCE7) : AppColors.dangerSoft,
                    fg: change >= 0 ? const Color(0xFF166534) : AppColors.danger,
                    icon: 'trending_up',
                    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10)),
              ]),
              const SizedBox(height: 16),
              _Chart(week, days),
            ]),
          ),
          const SizedBox(height: 22),
          _group('Account & App', [
            _row('person', 'Account Settings', onTap: () => comingSoon(context, 'Account Settings')),
            _row('notifications', 'Notifications',
                trailing: [Pill('$reminders active', size: 12, padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 10))],
                onTap: () => comingSoon(context, 'Pengaturan notifikasi')),
            _row('dark_mode', 'Appearance',
                chevron: false,
                trailing: [
                  T(dark ? 'Dark' : 'Light', ts(13, w500, color: AppColors.textMuted)),
                  const SizedBox(width: 10),
                  Toggle(dark, onChanged: (v) => state.setTheme(v ? 'dark' : 'light')),
                ]),
            _row('label', 'Categories & Tags', onTap: () => comingSoon(context, 'Categories & Tags')),
          ]),
          const SizedBox(height: 22),
          _group('Support & Trust', [
            _row('security', 'Privacy & Security', onTap: () => comingSoon(context, 'Privacy & Security')),
            _row('help', 'Help & Support', onTap: () => comingSoon(context, 'Help & Support')),
            _row('logout', 'Log Out', danger: true, onTap: () => _logout(context)),
          ]),
          const SizedBox(height: 22),
          Center(child: T('FlowTask v1.0.0', ts(12, w600, color: AppColors.textMuted))),
          const SizedBox(height: 2),
          Center(child: T('Crafted for tranquil focus', ts(12, w500, color: AppColors.textSubtle))),
        ]),
      ),
    );
  }

  Widget _group(String title, List<Widget> rows) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        T(title.toUpperCase(), ts(12, w800, color: AppColors.textMuted, ls: 0.08)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 18),
          decoration: cardDeco(radius: AppRadius.cardLg),
          child: Column(children: rows),
        ),
      ]);

  Widget _row(String icon, String label,
      {List<Widget> trailing = const [], bool chevron = true, bool danger = false, VoidCallback? onTap}) {
    return Tap(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          IconTile(icon,
              size: 42,
              iconSize: 20,
              bg: danger ? AppColors.dangerSoft : AppColors.lavender,
              fg: danger ? AppColors.danger : AppColors.primary),
          const SizedBox(width: 14),
          Expanded(child: T(label, ts(16, w600, color: danger ? AppColors.danger : AppColors.text))),
          ...trailing,
          if (trailing.isNotEmpty && chevron) const SizedBox(width: 10),
          if (danger)
            const AppIcon('arrow_forward', size: 20, color: AppColors.danger)
          else if (chevron)
            const AppIcon('chevron_right', size: 20, color: AppColors.textSubtle),
        ]),
      ),
    );
  }
}

class _Chart extends StatelessWidget {
  final List<int> week;
  final List<DateTime> days;
  const _Chart(this.week, this.days);

  @override
  Widget build(BuildContext context) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final labels = [for (final d in days) letters[d.weekday - 1]];
    final max = week.fold(0, (a, b) => a > b ? a : b);
    final sorted = [...week]..sort();
    final topTwo = max == 0 ? <int>{} : {for (var i = 0; i < 7; i++) if (week[i] > 0 && week[i] >= sorted[5]) i};
    return SizedBox(
      height: 190,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 7; i++)
            Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              if (topTwo.contains(i)) ...[
                Pill('${week[i]} ${week[i] == 1 ? 'task' : 'tasks'}',
                    bg: AppColors.primary,
                    fg: Colors.white,
                    size: 10,
                    padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 7)),
                const SizedBox(height: 8),
              ],
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: max == 0 ? 40 : 40 + 90 * week[i] / max),
                duration: motion(context, Duration(milliseconds: 600 + i * 60)),
                curve: kEase,
                builder: (context, h, _) => Container(
                  width: 34,
                  height: h,
                  decoration: BoxDecoration(
                    gradient: topTwo.contains(i) ? AppColors.gradientPrimaryVertical : null,
                    color: topTwo.contains(i) ? null : AppColors.lavender,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              T(labels[i], ts(12, topTwo.contains(i) ? w700 : w600, color: topTwo.contains(i) ? AppColors.primary : AppColors.textMuted)),
            ]),
        ],
      ),
    );
  }
}
