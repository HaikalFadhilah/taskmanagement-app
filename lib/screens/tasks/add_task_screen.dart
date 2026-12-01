import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/primary_button.dart';

class AddTaskScreen extends StatefulWidget {
  final String? editTaskId;
  const AddTaskScreen({super.key, this.editTaskId});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _project = TextEditingController();
  String? _categoryId;
  DateTime _date = DateTime.now();
  TimeOfDay? _start;
  TimeOfDay? _end;
  String _priority = 'medium';
  final List<String> _assignees = [];
  final List<_SubtaskDraft> _subtasks = [];
  bool _reminder = false;
  bool _loaded = false;
  String? _error;

  static const _avatarOptions = [
    'assets/images/home-01.jpg',
    'assets/images/home-02.jpg',
    'assets/images/home-03.jpg',
    'assets/images/home-04.jpg',
    'assets/images/home-05.jpg',
  ];

  @override
  void dispose() {
    _title.dispose(); _desc.dispose(); _project.dispose();
    for (final s in _subtasks) {
      s.controller.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final state = AppScope.read(context);
    if (widget.editTaskId != null) {
      final t = state.tasks.where((e) => e.id == widget.editTaskId).cast<TaskItem?>().firstOrNull;
      if (t != null) {
        _title.text = t.title;
        _desc.text = t.description ?? '';
        _project.text = t.project ?? '';
        _categoryId = t.categoryId;
        _date = DateTime.tryParse(t.date) ?? DateTime.now();
        _start = _parseTod(t.startTime);
        _end = _parseTod(t.endTime);
        _priority = t.priority;
        _assignees.addAll(t.assignees);
        _subtasks.addAll(t.subtasks.map((s) => _SubtaskDraft(id: s.id, controller: TextEditingController(text: s.title), done: s.done)));
        _reminder = t.reminderMinutes != null;
      }
    } else {
      _assignees.add('assets/images/home-01.jpg');
    }
  }

  TimeOfDay? _parseTod(String? hm) {
    if (hm == null || !hm.contains(':')) return null;
    final p = hm.split(':');
    return TimeOfDay(hour: int.tryParse(p[0]) ?? 0, minute: int.tryParse(p[1]) ?? 0);
  }

  String _fmtTod(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  String _fmtDate(DateTime d) => DateFormat('EEEE, MMM d, yyyy').format(d);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2035));
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime(bool start) async {
    final initial = start ? (_start ?? const TimeOfDay(hour: 10, minute: 0)) : (_end ?? const TimeOfDay(hour: 11, minute: 0));
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        if (start) {
          _start = picked;
        } else {
          _end = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    setState(() => _error = null);
    final title = _title.text.trim();
    if (title.isEmpty) { setState(() => _error = 'Judul task wajib diisi'); return; }
    if (_start != null && _end != null) {
      final s = _start!.hour * 60 + _start!.minute;
      final e = _end!.hour * 60 + _end!.minute;
      if (e <= s) { setState(() => _error = 'Jam selesai harus setelah jam mulai'); return; }
    }
    final state = AppScope.read(context);
    final now = DateTime.now().toIso8601String();
    final userId = state.currentUser!.id;
    final subtasks = _subtasks
        .where((s) => s.controller.text.trim().isNotEmpty)
        .map((s) => Subtask(id: s.id ?? state.storage.newId(), title: s.controller.text.trim(), done: s.done))
        .toList();

    TaskItem task;
    if (widget.editTaskId != null) {
      final old = state.tasks.firstWhere((t) => t.id == widget.editTaskId);
      task = old.copyWith(
        title: title,
        description: _desc.text.trim(),
        clearDescription: _desc.text.trim().isEmpty,
        categoryId: _categoryId,
        clearCategoryId: _categoryId == null,
        project: _project.text.trim(),
        clearProject: _project.text.trim().isEmpty,
        priority: _priority,
        date: DateFormat('yyyy-MM-dd').format(_date),
        startTime: _start == null ? null : _fmtTod(_start!),
        clearStartTime: _start == null,
        endTime: _end == null ? null : _fmtTod(_end!),
        clearEndTime: _end == null,
        subtasks: subtasks,
        assignees: List<String>.from(_assignees),
        reminderMinutes: _reminder ? 15 : null,
        clearReminderMinutes: !_reminder,
        updatedAt: now,
      );
    } else {
      task = TaskItem(
        id: state.storage.newId(),
        userId: userId,
        title: title,
        description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        categoryId: _categoryId,
        project: _project.text.trim().isEmpty ? null : _project.text.trim(),
        priority: _priority,
        date: DateFormat('yyyy-MM-dd').format(_date),
        startTime: _start == null ? null : _fmtTod(_start!),
        endTime: _end == null ? null : _fmtTod(_end!),
        status: 'todo',
        subtasks: subtasks,
        assignees: List<String>.from(_assignees),
        reminderMinutes: _reminder ? 15 : null,
        createdAt: now,
        updatedAt: now,
      );
    }
    await state.saveTask(state.normalizeTask(task));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final isEdit = widget.editTaskId != null;
    final categories = state.categories;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(children: [
                InkWell(onTap: () => Navigator.pop(context), borderRadius: BorderRadius.circular(99), child: Container(width: 44, height: 44, decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle), child: const Icon(Icons.close_rounded, color: AppColors.primary))),
                Expanded(child: Center(child: Text(isEdit ? 'Edit Task' : 'Add New Task', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text)))),
                const SizedBox(width: 44),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                children: [
                  _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('TASK TITLE'),
                    TextField(controller: _title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text), decoration: const InputDecoration(hintText: 'e.g. Design System Review', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, contentPadding: EdgeInsets.zero)),
                  ])),
                  const SizedBox(height: 12),
                  _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('DESCRIPTION'),
                    TextField(controller: _desc, maxLines: 3, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.text), decoration: const InputDecoration(hintText: 'Add context, deliverables, or links...', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, contentPadding: EdgeInsets.zero)),
                  ])),
                  const SizedBox(height: 12),
                  _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('PROJECT / LABEL'),
                    TextField(controller: _project, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text), decoration: const InputDecoration(hintText: 'e.g. Fintech Revamp', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, contentPadding: EdgeInsets.zero)),
                  ])),
                  const SizedBox(height: 20),
                  _section('Category'),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: categories.map((c) {
                    final selected = c.id == _categoryId;
                    return GestureDetector(
                      onTap: () => setState(() => _categoryId = selected ? null : c.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(color: selected ? AppColors.primaryDark : AppColors.lavenderLow, borderRadius: BorderRadius.circular(99)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(width: 8, height: 8, decoration: BoxDecoration(color: Color(int.parse(c.color.replaceFirst('#', '0xFF'))), shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text(c.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.textMuted)),
                        ]),
                      ),
                    );
                  }).toList()),
                  const SizedBox(height: 20),
                  _section('Schedule & Time'),
                  const SizedBox(height: 10),
                  _tile(icon: Icons.calendar_today_rounded, label: 'Due Date', value: _fmtDate(_date), onTap: _pickDate),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _tile(icon: Icons.schedule_rounded, label: 'Start', value: _start == null ? 'Set time' : _start!.format(context), onTap: () => _pickTime(true))),
                    const SizedBox(width: 12),
                    Expanded(child: _tile(icon: Icons.update_rounded, label: 'End', value: _end == null ? 'Set time' : _end!.format(context), onTap: () => _pickTime(false))),
                  ]),
                  const SizedBox(height: 20),
                  _section('Priority'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(99)),
                    child: Row(children: ['low', 'medium', 'high'].map((p) {
                      final sel = p == _priority;
                      final label = p[0].toUpperCase() + p.substring(1);
                      return Expanded(child: GestureDetector(
                        onTap: () => setState(() => _priority = p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(color: sel ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(99), boxShadow: sel ? AppShadow.soft : null),
                          child: Center(child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: sel ? Colors.white : AppColors.textMuted))),
                        ),
                      ));
                    }).toList()),
                  ),
                  const SizedBox(height: 20),
                  _section('Assigned Team'),
                  const SizedBox(height: 10),
                  _card(child: Wrap(spacing: 10, runSpacing: 10, children: [
                    ..._avatarOptions.map((a) {
                      final sel = _assignees.contains(a);
                      return GestureDetector(
                        onTap: () => setState(() { sel ? _assignees.remove(a) : _assignees.add(a); }),
                        child: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: sel ? AppColors.primary : Colors.transparent, width: 2)),
                          child: CircleAvatar(backgroundImage: AssetImage(a)),
                        ),
                      );
                    }),
                  ])),
                  const SizedBox(height: 20),
                  _section('Subtasks'),
                  const SizedBox(height: 10),
                  _card(child: Column(children: [
                    ..._subtasks.asMap().entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(children: [
                        GestureDetector(onTap: () => setState(() => e.value.done = !e.value.done), child: Container(width: 24, height: 24, decoration: BoxDecoration(color: e.value.done ? AppColors.success : AppColors.lavenderStrong, shape: BoxShape.circle), child: e.value.done ? const Icon(Icons.check, size: 14, color: Colors.white) : null)),
                        const SizedBox(width: 10),
                        Expanded(child: TextField(controller: e.value.controller, decoration: const InputDecoration(isDense: true, hintText: 'Subtask title', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, contentPadding: EdgeInsets.zero))),
                        IconButton(onPressed: () => setState(() { e.value.controller.dispose(); _subtasks.removeAt(e.key); }), icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSubtle)),
                      ]),
                    )),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(onPressed: () => setState(() => _subtasks.add(_SubtaskDraft(controller: TextEditingController()))), icon: const Icon(Icons.add_circle_outline_rounded), label: const Text('Add subtask'), style: TextButton.styleFrom(foregroundColor: AppColors.primary)),
                    ),
                  ])),
                  const SizedBox(height: 20),
                  _card(child: Row(children: [
                    Container(width: 40, height: 40, decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle), child: const Icon(Icons.notifications_active_outlined, color: AppColors.primary)),
                    const SizedBox(width: 12),
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Set Reminder', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)), Text('15 minutes before start', style: TextStyle(fontSize: 13, color: AppColors.textMuted))])),
                    Switch(value: _reminder, activeTrackColor: AppColors.primary, onChanged: (v) => setState(() => _reminder = v)),
                  ])),
                  if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600))],
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.95), boxShadow: AppShadow.nav),
              child: PrimaryButton(label: isEdit ? 'Save Changes' : 'Create Task', icon: Icons.add_task_rounded, onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSubtle, letterSpacing: 0.8)));
  Widget _section(String t) => Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted));
  Widget _card({required Widget child}) => Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.lavenderLow, borderRadius: BorderRadius.circular(24)), child: child);
  Widget _tile({required IconData icon, required String label, required String value, required VoidCallback onTap}) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.lavenderLow, borderRadius: BorderRadius.circular(20)), child: Row(children: [
      Container(width: 40, height: 40, decoration: const BoxDecoration(color: AppColors.lavenderStrong, shape: BoxShape.circle), child: Icon(icon, color: AppColors.primary, size: 20)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)), Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text))])),
      const Icon(Icons.chevron_right_rounded, color: AppColors.textSubtle),
    ])));
  }
}

class _SubtaskDraft {
  final String? id;
  final TextEditingController controller;
  bool done;
  _SubtaskDraft({this.id, required this.controller, this.done = false});
}
