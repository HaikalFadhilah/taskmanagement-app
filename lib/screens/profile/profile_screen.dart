import 'package:flutter/material.dart';

import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final tasks = state.tasks;
    if (user == null) return const SizedBox.shrink();

    final completed = tasks.where((t) => t.status == 'done').length;
    final inProgress = tasks.where((t) => t.status == 'in_progress').length;
    final projects = tasks.map((t) => t.project).whereType<String>().where((p) => p.trim().isNotEmpty).toSet().length;
    final week = _weekCounts(tasks);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          const Center(child: Text('Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text))),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(28), boxShadow: AppShadow.card),
            child: Column(children: [
              Stack(children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.gradientPrimary),
                  child: const CircleAvatar(radius: 48, backgroundImage: AssetImage('assets/images/home-01.jpg')),
                ),
                Positioned(right: 4, bottom: 4, child: Container(width: 18, height: 18, decoration: BoxDecoration(color: AppColors.success, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)))),
              ]),
              const SizedBox(height: 16),
              Text(user.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text)),
              const SizedBox(height: 4),
              Text(user.email, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _editProfile(context, state, user.name),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit Profile'),
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, side: const BorderSide(color: AppColors.lavenderStrong), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99))),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _stat('Completed', '$completed', Icons.task_alt_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _stat('In Progress', '$inProgress', Icons.timelapse_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _stat('Projects', '$projects', Icons.folder_copy_outlined)),
          ]),
          const SizedBox(height: 20),
          _weeklyCard(week),
          const SizedBox(height: 20),
          _group('ACCOUNT & APP', [
            _row(Icons.person_outline_rounded, 'Account Settings', trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSubtle), onTap: () => _editProfile(context, state, user.name)),
            _row(Icons.notifications_none_rounded, 'Notifications', trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSubtle), onTap: () => _soon(context, 'Notifikasi')),
            _row(Icons.dark_mode_outlined, 'Appearance', trailing: Switch(value: user.theme == 'dark', activeTrackColor: AppColors.primary, onChanged: (v) => state.setTheme(v ? 'dark' : 'light')), onTap: () => state.setTheme(user.theme == 'dark' ? 'light' : 'dark')),
          ]),
          const SizedBox(height: 16),
          _group('SUPPORT & TRUST', [
            _row(Icons.security_outlined, 'Privacy & Security', trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSubtle), onTap: () => _soon(context, 'Privasi & keamanan')),
            _row(Icons.help_outline_rounded, 'Help & Support', trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSubtle), onTap: () => _soon(context, 'Bantuan')),
            _row(Icons.logout_rounded, 'Log Out', iconBg: AppColors.dangerSoft, iconColor: AppColors.danger, textColor: AppColors.danger, trailing: const Icon(Icons.arrow_forward_rounded, color: AppColors.danger), onTap: () async {
              Navigator.of(context).popUntil((r) => r.isFirst);
              await state.logout();
            }),
          ]),
          const SizedBox(height: 24),
          const Center(child: Text('FlowTask v1.0.0', style: TextStyle(fontSize: 12, color: AppColors.textSubtle, fontWeight: FontWeight.w500))),
          const SizedBox(height: 4),
          const Center(child: Text('Crafted for tranquil focus', style: TextStyle(fontSize: 11, color: AppColors.textSubtle))),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), boxShadow: AppShadow.card),
      child: Column(children: [
        Container(width: 32, height: 32, decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle), child: Icon(icon, size: 18, color: AppColors.primary)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primary)),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
      ]),
    );
  }

  Widget _weeklyCard(List<int> counts) {
    final max = counts.fold<int>(1, (a, b) => b > a ? b : a);
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(28), boxShadow: AppShadow.card),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Weekly Productivity', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text)),
            SizedBox(height: 2),
            Text('Tasks completed this week', style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(99)), child: const Text('+18%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF166534)))),
        ]),
        const SizedBox(height: 20),
        SizedBox(
          height: 140,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: List.generate(7, (i) {
            final v = counts[i];
            final h = (v / max) * 90 + 10;
            final highlight = v == max && v > 0;
            return Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text('$v', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSubtle)),
              const SizedBox(height: 6),
              Container(width: 22, height: h, decoration: BoxDecoration(gradient: highlight ? AppColors.gradientPrimaryVertical : null, color: highlight ? null : AppColors.lavender, borderRadius: BorderRadius.circular(99))),
              const SizedBox(height: 8),
              Text(days[i], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: highlight ? AppColors.primary : AppColors.textSubtle)),
            ]));
          })),
        ),
      ]),
    );
  }

  Widget _group(String title, List<Widget> children) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(left: 8, bottom: 8), child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8))),
      Container(decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), boxShadow: AppShadow.card), child: Column(children: children)),
    ]);
  }

  Widget _row(IconData icon, String label, {Widget? trailing, VoidCallback? onTap, Color? iconBg, Color? iconColor, Color? textColor}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: iconBg ?? AppColors.lavender, shape: BoxShape.circle), child: Icon(icon, color: iconColor ?? AppColors.primary, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textColor ?? AppColors.text))),
          ?trailing,
        ]),
      ),
    );
  }

  void _soon(BuildContext context, String what) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$what segera hadir')));
  }

  Future<void> _editProfile(BuildContext context, dynamic state, String currentName) async {
    final ctrl = TextEditingController(text: currentName);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) await state.updateProfile(name: name);
  }

  static List<int> _weekCounts(List tasks) {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final counts = List<int>.filled(7, 0);
    for (final t in tasks) {
      final c = t.completedAt;
      if (c == null) continue;
      final d = DateTime.tryParse(c);
      if (d == null) continue;
      final day = DateTime(d.year, d.month, d.day);
      final diff = day.difference(monday).inDays;
      if (diff >= 0 && diff < 7) counts[diff]++;
    }
    return counts;
  }
}
