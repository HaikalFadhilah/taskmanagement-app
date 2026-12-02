import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';

const kTeamPhotos = [
  'assets/images/s07-00.jpg',
  'assets/images/s07-01.jpg',
  'assets/images/s07-02.jpg',
  'assets/images/home-03.jpg',
  'assets/images/home-04.jpg',
  'assets/images/home-05.jpg',
  'assets/images/home-06.jpg',
  'assets/images/s08-06.jpg',
  'assets/images/s08-07.jpg',
];

class AddTaskScreen extends StatefulWidget {
  final String? editTaskId;
  const AddTaskScreen({super.key, this.editTaskId});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _newSub = TextEditingController();
  String _category = 'cat_work';
  late DateTime _date;
  TimeOfDay _start = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 11, minute: 30);
  String _priority = 'high';
  List<String> _team = kTeamPhotos.take(3).toList();
  List<Subtask> _subs = [];
  bool _reminder = true;
  bool _addingSub = false;
  String? _titleError;
  TaskItem? _editing;

  bool get _isEdit => _editing != null;

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.editTaskId != null && _editing == null) {
      final t = AppScope.read(context).tasks.where((t) => t.id == widget.editTaskId).firstOrNull;
      if (t != null) {
        _editing = t;
        _title.text = t.title;
        _desc.text = t.description ?? '';
        _category = t.categoryId ?? _category;
        _date = DateTime.tryParse(t.date) ?? _date;
        _start = _parse(t.startTime) ?? _start;
        _end = _parse(t.endTime) ?? _end;
        _priority = t.priority;
        _team = List.of(t.assignees);
        _subs = List.of(t.subtasks);
        _reminder = t.reminderMinutes != null;
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _newSub.dispose();
    super.dispose();
  }

  TimeOfDay? _parse(String? hm) {
    if (hm == null) return null;
    final p = hm.split(':');
    return TimeOfDay(hour: int.tryParse(p[0]) ?? 0, minute: p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
  }

  String _fmt(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  String _ampm(TimeOfDay t) => DateFormat('hh:mm a').format(DateTime(2000, 1, 1, t.hour, t.minute));
  int _m(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime(bool start) async {
    final t = await showTimePicker(context: context, initialTime: start ? _start : _end);
    if (t == null) return;
    setState(() {
      if (start) {
        _start = t;
        if (_m(_end) <= _m(_start)) _end = TimeOfDay(hour: (t.hour + 1) % 24, minute: t.minute);
      } else {
        _end = t;
      }
    });
  }

  Future<void> _pickTeam() async {
    final picked = Set.of(_team);
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            T('Assign team', ts(18, w800, ls: -0.02)),
            const SizedBox(height: 16),
            Wrap(spacing: 14, runSpacing: 14, children: [
              for (final p in kTeamPhotos)
                Tap(
                  onTap: () => setSheet(() => picked.contains(p) ? picked.remove(p) : picked.add(p)),
                  child: Stack(children: [
                    Avatar(p, size: 52, ring: false),
                    if (picked.contains(p))
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                            radius: 10,
                            backgroundColor: AppColors.primary,
                            child: AppIcon('check', size: 14, color: Colors.white)),
                      ),
                  ]),
                ),
            ]),
            const SizedBox(height: 20),
            PrimaryButton('Done', icon: false, onTap: () => Navigator.pop(ctx)),
          ]),
        ),
      ),
    );
    setState(() => _team = kTeamPhotos.where(picked.contains).toList());
  }

  void _addSub() {
    final text = _newSub.text.trim();
    if (text.isEmpty) {
      setState(() => _addingSub = false);
      return;
    }
    setState(() {
      _subs.add(Subtask(id: AppScope.read(context).storage.newId(), title: text));
      _newSub.clear();
    });
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Judul task wajib diisi.');
      return;
    }
    if (_m(_end) <= _m(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Jam selesai harus setelah jam mulai.')));
      return;
    }
    final state = AppScope.read(context);
    final now = DateTime.now().toIso8601String();
    final cats = {'cat_work': 'Work', 'cat_personal': 'Personal', 'cat_design': 'Design', 'cat_meeting': 'Meeting'};
    final base = _editing ??
        TaskItem(
          id: state.storage.newId(),
          userId: state.currentUser!.id,
          title: title,
          priority: _priority,
          date: '',
          status: 'todo',
          createdAt: now,
          updatedAt: now,
        );
    final task = base.copyWith(
      title: title,
      description: _desc.text.trim(),
      clearDescription: _desc.text.trim().isEmpty,
      categoryId: _category,
      project: base.project ?? cats[_category],
      priority: _priority,
      date: DateFormat('yyyy-MM-dd').format(_date),
      startTime: _fmt(_start),
      endTime: _fmt(_end),
      subtasks: _subs,
      assignees: _team,
      reminderMinutes: _reminder ? 15 : null,
      clearReminderMinutes: !_reminder,
      updatedAt: now,
    );
    await state.saveTask(state.normalizeTask(task));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus task?'),
        content: Text('"${_editing!.title}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Hapus', style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await AppScope.read(context).deleteTask(_editing!.id);
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  // ---------------------------------------------------------------- ui
  InputDecoration get _bare => const InputDecoration(
        isCollapsed: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      );

  Widget _fieldCard(String label, Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Overline(label),
          const SizedBox(height: 8),
          child,
        ]),
      );

  Widget _whiteRow({required Widget child, VoidCallback? onTap}) => Tap(
        onTap: onTap,
        child: Container(padding: const EdgeInsets.all(16), decoration: cardDeco(), child: child),
      );

  @override
  Widget build(BuildContext context) {
    final cats = [
      ('cat_work', 'Work', AppColors.primaryDark),
      ('cat_personal', 'Personal', AppColors.success),
      ('cat_design', 'Design', AppColors.primarySoft),
      ('cat_meeting', 'Meeting', AppColors.warning),
    ];
    final doneSubs = _subs.where((s) => s.done).length;
    final pct = _subs.isEmpty ? 0 : (doneSubs * 100 / _subs.length).round();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: stagger([
            TopBar(_isEdit ? 'Edit Task' : 'Add New Task', left: 'close'),
            const SizedBox(height: 22),
            _fieldCard(
              'Task title',
              TextField(
                controller: _title,
                maxLines: null,
                style: ts(19, w800, ls: -0.02, lh: 26),
                cursorColor: AppColors.primary,
                onChanged: (_) => _titleError == null ? null : setState(() => _titleError = null),
                decoration: _bare.copyWith(
                    hintText: 'What needs to be done?', hintStyle: ts(19, w800, color: AppColors.textSubtle, ls: -0.02)),
              ),
            ),
            if (_titleError != null) ...[
              const SizedBox(height: 6),
              T(_titleError!, ts(12, w600, color: AppColors.danger)),
            ],
            const SizedBox(height: 22),
            _fieldCard(
              'Description',
              TextField(
                controller: _desc,
                maxLines: null,
                minLines: 2,
                style: ts(14, w500, lh: 22),
                cursorColor: AppColors.primary,
                decoration: _bare.copyWith(
                    hintText: 'Add details, links or notes', hintStyle: ts(14, w500, color: AppColors.textSubtle)),
              ),
            ),
            const SizedBox(height: 22),
            const FieldLabel('Category'),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in cats)
                Pill(c.$2,
                    bg: _category == c.$1 ? AppColors.lavenderStrong : AppColors.surface,
                    fg: _category == c.$1 ? AppColors.primaryDark : AppColors.textMuted,
                    size: 14,
                    weight: _category == c.$1 ? w700 : w600,
                    dot: c.$3,
                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
                    onTap: () => setState(() => _category = c.$1)),
            ]),
            const SizedBox(height: 22),
            const FieldLabel('Schedule & Time'),
            const SizedBox(height: 12),
            _whiteRow(
              onTap: _pickDate,
              child: Row(children: [
                const IconTile('calendar_today', size: 46, radius: 16),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    T('Due Date', ts(12, w600, color: AppColors.textMuted)),
                    const SizedBox(height: 2),
                    T(DateFormat('EEEE, MMM d, yyyy').format(_date), ts(17, w800, ls: -0.02), maxLines: 1),
                  ]),
                ),
                AppIcon('chevron_right', size: 22, color: AppColors.textSubtle),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              for (final s in [true, false]) ...[
                if (!s) const SizedBox(width: 12),
                Expanded(
                  child: _whiteRow(
                    onTap: () => _pickTime(s),
                    child: Row(children: [
                      IconTile(s ? 'schedule' : 'update', size: 40, iconSize: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          T(s ? 'Start' : 'End', ts(12, w600, color: AppColors.textMuted)),
                          const SizedBox(height: 2),
                          T(_ampm(s ? _start : _end), ts(17, w800), maxLines: 1),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 22),
            const FieldLabel('Priority'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(999)),
              child: Row(children: [
                for (final p in ['low', 'medium', 'high']) ...[
                  if (p != 'low') const SizedBox(width: 4),
                  Expanded(
                    child: Tap(
                      onTap: () => setState(() => _priority = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 44,
                        decoration: BoxDecoration(
                          color: _priority == p ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: _priority == p ? AppShadow.soft : null,
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (_priority == p && p == 'high') ...[
                            const AppIcon('priority_high', size: 18, color: Colors.white),
                            const SizedBox(width: 6),
                          ],
                          T('${p[0].toUpperCase()}${p.substring(1)}',
                              ts(14, _priority == p ? w700 : w600,
                                  color: _priority == p ? Colors.white : AppColors.textMuted)),
                        ]),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 22),
            Row(children: [
              const FieldLabel('Assigned Team'),
              const Spacer(),
              T('${_team.length} Collaborators', ts(13, w600, color: AppColors.primary)),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
              child: Row(children: [
                if (_team.isEmpty)
                  T('Belum ada anggota', ts(14, w500, color: AppColors.textMuted))
                else
                  AvatarStack(_team.take(3).toList(),
                      size: 44, overlap: 12, extra: _team.length > 3 ? '+${_team.length - 3}' : null, extraBg: AppColors.lavender),
                const Spacer(),
                Pill('Add',
                    icon: 'person_add',
                    size: 14,
                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
                    onTap: _pickTeam),
              ]),
            ),
            const SizedBox(height: 22),
            Row(children: [
              FieldLabel('Subtasks ($doneSubs/${_subs.length})'),
              const Spacer(),
              T('$pct% completed', ts(13, w700, color: AppColors.primary)),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
              child: Column(children: [
                for (final s in _subs)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      RoundCheck(s.done,
                          doneColor: const Color(0xFF166534),
                          onTap: () => setState(() {
                                final i = _subs.indexOf(s);
                                _subs[i] = s.copyWith(done: !s.done);
                              })),
                      const SizedBox(width: 8),
                      Expanded(
                        child: T(
                            s.title,
                            ts(15, w500,
                                color: s.done ? AppColors.textSubtle : AppColors.text,
                                deco: s.done ? TextDecoration.lineThrough : null),
                            maxLines: 1),
                      ),
                      Tap(
                        onTap: () => setState(() => _subs.remove(s)),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: AppIcon('close', size: 18, color: AppColors.textSubtle),
                        ),
                      ),
                    ]),
                  ),
                if (_addingSub)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      const SizedBox(width: 34),
                      Expanded(
                        child: TextField(
                          controller: _newSub,
                          autofocus: true,
                          style: ts(15, w500),
                          cursorColor: AppColors.primary,
                          onSubmitted: (_) => _addSub(),
                          decoration: _bare.copyWith(
                              hintText: 'Nama subtask, lalu Enter', hintStyle: ts(15, w500, color: AppColors.textSubtle)),
                        ),
                      ),
                      Tap(onTap: _addSub, child: AppIcon('check', size: 20, color: AppColors.primary)),
                    ]),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Tap(
                    onTap: () => setState(() => _addingSub = true),
                    child: SizedBox(
                      width: double.infinity,
                      child: Row(children: [
                        AppIcon('add_circle', size: 20, color: AppColors.primary),
                        const SizedBox(width: 8),
                        T('Add subtask', ts(14, w700, color: AppColors.primary)),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: cardDeco(color: AppColors.lavenderLow, shadow: false),
              child: Row(children: [
                const IconTile('notifications_active', size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    T('Set Reminder', ts(17, w800)),
                    const SizedBox(height: 2),
                    T('15 minutes before start', ts(13, w500, color: AppColors.textMuted)),
                  ]),
                ),
                Toggle(_reminder, onChanged: (v) => setState(() => _reminder = v)),
              ]),
            ),
            const SizedBox(height: 22),
            PrimaryButton(_isEdit ? 'Save Changes' : 'Create Task', icon: false, onTap: _save),
            if (_isEdit) ...[
              const SizedBox(height: 14),
              Center(
                child: Tap(
                  onTap: _delete,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      AppIcon('delete', size: 20, color: AppColors.danger),
                      const SizedBox(width: 6),
                      T('Delete Task', ts(15, w700, color: AppColors.danger)),
                    ]),
                  ),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
