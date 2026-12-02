import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/category.dart';
import '../models/task.dart';
import '../models/user.dart';

class LocalStorage {
  static const _usersKey = 'flowtask_users';
  static const _categoriesKey = 'flowtask_categories';
  static const _tasksKey = 'flowtask_tasks';
  static const _sessionUserIdKey = 'flowtask_session_user_id';
  static const _onboardingDoneKey = 'flowtask_onboarding_done';
  static const _seededKey = 'flowtask_seeded';

  final SharedPreferences _prefs;
  final Uuid _uuid = const Uuid();

  LocalStorage(this._prefs);

  static Future<LocalStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);
    await storage._ensureSeeded();
    return storage;
  }

  String newId() => _uuid.v4();

  String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  bool get onboardingDone => _prefs.getBool(_onboardingDoneKey) ?? false;
  Future<void> setOnboardingDone() => _prefs.setBool(_onboardingDoneKey, true);

  String? get sessionUserId => _prefs.getString(_sessionUserIdKey);
  Future<void> setSessionUserId(String? userId) async {
    if (userId == null) {
      await _prefs.remove(_sessionUserIdKey);
    } else {
      await _prefs.setString(_sessionUserIdKey, userId);
    }
  }

  List<User> getUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveUsers(List<User> users) async {
    await _prefs.setString(
      _usersKey,
      jsonEncode(users.map((e) => e.toJson()).toList()),
    );
  }

  List<Category> getCategories() {
    final raw = _prefs.getString(_categoriesKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCategories(List<Category> categories) async {
    await _prefs.setString(
      _categoriesKey,
      jsonEncode(categories.map((e) => e.toJson()).toList()),
    );
  }

  List<TaskItem> getTasks() {
    final raw = _prefs.getString(_tasksKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<TaskItem> tasks) async {
    await _prefs.setString(
      _tasksKey,
      jsonEncode(tasks.map((e) => e.toJson()).toList()),
    );
  }

  User? getUserById(String id) {
    for (final u in getUsers()) {
      if (u.id == id) return u;
    }
    return null;
  }

  User? getUserByEmail(String email) {
    final lower = email.toLowerCase().trim();
    for (final u in getUsers()) {
      if (u.email.toLowerCase().trim() == lower) return u;
    }
    return null;
  }

  Future<User> createUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final users = getUsers();
    final now = DateTime.now().toIso8601String();
    final user = User(
      id: newId(),
      name: name.trim(),
      email: email.trim(),
      passwordHash: hashPassword(password),
      theme: 'light',
      createdAt: now,
    );
    users.add(user);
    await saveUsers(users);
    return user;
  }

  Future<void> updateUser(User user) async {
    final users = getUsers();
    final idx = users.indexWhere((u) => u.id == user.id);
    if (idx != -1) {
      users[idx] = user;
      await saveUsers(users);
    }
  }

  // ---- completion log: one entry per time a task was completed.
  // Kept apart from the tasks so stats survive deleting a task.
  static const _completionLogKey = 'flowtask_completion_log';

  List<Map<String, dynamic>> _readLog() {
    final raw = _prefs.getString(_completionLogKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<void> _writeLog(List<Map<String, dynamic>> log) =>
      _prefs.setString(_completionLogKey, jsonEncode(log));

  /// Completion times for [userId], oldest first.
  List<DateTime> getCompletions(String userId) => _readLog()
      .where((e) => e['userId'] == userId)
      .map((e) => DateTime.parse(e['at'] as String))
      .toList()
    ..sort();

  Future<void> addCompletion(String userId, String taskId, DateTime at) async {
    final log = _readLog()..add({'userId': userId, 'taskId': taskId, 'at': at.toIso8601String()});
    await _writeLog(log);
  }

  /// Undo the latest completion of [taskId] (task un-checked again).
  Future<void> removeCompletion(String userId, String taskId) async {
    final log = _readLog();
    final i = log.lastIndexWhere((e) => e['userId'] == userId && e['taskId'] == taskId);
    if (i != -1) {
      log.removeAt(i);
      await _writeLog(log);
    }
  }

  List<TaskItem> getTasksForUser(String userId) {
    return getTasks().where((t) => t.userId == userId).toList();
  }

  Future<void> upsertTask(TaskItem task) async {
    final tasks = getTasks();
    final idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx == -1) {
      tasks.add(task);
    } else {
      tasks[idx] = task;
    }
    await saveTasks(tasks);
  }

  Future<void> deleteTask(String taskId) async {
    final tasks = getTasks()..removeWhere((t) => t.id == taskId);
    await saveTasks(tasks);
  }

  static const _demoEmail = 'meifta@flowtask.app';
  static const _seedVersionKey = 'flowtask_seed_version';
  static const _seedVersion = 4;
  static String _demoFlag(String userId) => 'flowtask_demo_seeded_$userId';

  /// Seeds the demo account with the data shown in the design.
  /// Re-seeding (when [_seedVersion] grows) only replaces the demo account's
  /// own data; accounts people registered themselves are left untouched.
  Future<void> _ensureSeeded() async {
    if ((_prefs.getInt(_seedVersionKey) ?? 0) >= _seedVersion) return;

    final users = getUsers();
    final old = users.where((u) => u.email.toLowerCase() == _demoEmail).toList();
    final userId = old.isNotEmpty ? old.first.id : newId();
    users.removeWhere((u) => u.email.toLowerCase() == _demoEmail);
    users.add(User(
      id: userId,
      name: 'Meifta Fauziyah',
      email: _demoEmail,
      passwordHash: hashPassword('password123'),
      avatar: 'assets/images/home-02.jpg',
      theme: old.isNotEmpty ? old.first.theme : 'light',
      createdAt: old.isNotEmpty ? old.first.createdAt : DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
    ));

    final data = _demoData(userId, DateTime.now());
    final log = _readLog()..removeWhere((e) => e['userId'] == userId);
    log.addAll(data.log);
    await _writeLog(log);

    final keep = getTasks().where((t) => t.userId != userId).toList();
    await saveUsers(users);
    if (getCategories().isEmpty) await saveCategories(_demoCategories());
    await saveTasks([...keep, ...data.tasks]);
    await _prefs.setInt(_seedVersionKey, _seedVersion);
    await _prefs.setBool(_seededKey, true);
    await _prefs.setBool(_demoFlag(userId), true);
  }

  /// Gives any freshly created account the same rich demo dataset so every
  /// screen has something to show. Runs once per user; deleting everything
  /// afterwards is respected.
  Future<void> seedDemoForUser(String userId) async {
    if (getTasksForUser(userId).isNotEmpty) return;
    if (_prefs.getBool(_demoFlag(userId)) ?? false) return;
    final data = _demoData(userId, DateTime.now());
    await _writeLog([..._readLog(), ...data.log]);
    await saveTasks([...getTasks(), ...data.tasks]);
    await _prefs.setBool(_demoFlag(userId), true);
  }

  static List<Category> _demoCategories() => const [
        Category(id: 'cat_work', name: 'Work', color: '#332B9A'),
        Category(id: 'cat_personal', name: 'Personal', color: '#22C55E'),
        Category(id: 'cat_design', name: 'Design', color: '#6C63E0'),
        Category(id: 'cat_meeting', name: 'Meeting', color: '#F59E0B'),
      ];

  /// Demo dataset for [userId]: 37 tasks spread across past, today and the
  /// next two weeks, plus a completion history for the profile charts.
  ({List<TaskItem> tasks, List<Map<String, dynamic>> log}) _demoData(
      String userId, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    String d(int days) {
      final dt = today.add(Duration(days: days));
      return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    }

    String ago(Duration x) => now.subtract(x).toIso8601String();
    String at(int days, int h, int m) => today.add(Duration(days: days, hours: h, minutes: m)).toIso8601String();
    List<Subtask> subs(List<String> titles, int done) => [
          for (var i = 0; i < titles.length; i++) Subtask(id: newId(), title: titles[i], done: i < done),
        ];
    List<String> img(List<String> names) => [for (final n in names) 'assets/images/$n.jpg'];

    TaskItem task({
      required String title,
      String? description,
      required String category,
      required String project,
      required String priority,
      required int day,
      required String start,
      required String end,
      required String status,
      required List<Subtask> subtasks,
      required List<String> team,
      String? completedAt,
      required Duration updated,
    }) =>
        TaskItem(
          id: newId(),
          userId: userId,
          title: title,
          description: description,
          categoryId: category,
          project: project,
          priority: priority,
          date: d(day),
          startTime: start,
          endTime: end,
          status: status,
          subtasks: subtasks,
          assignees: team,
          reminderMinutes: status == 'done' ? null : 15,
          completedAt: completedAt,
          createdAt: ago(const Duration(days: 7)),
          updatedAt: ago(updated),
        );

    final tasks = <TaskItem>[
      // ---- My Tasks (most recently updated -> top of the list)
      task(
          title: 'Sign-off on Core Banking UI Audit',
          description: '4 of 5 critical security blockers resolved',
          category: 'cat_work',
          project: 'Fintech Revamp',
          priority: 'high',
          day: 6,
          start: '16:00',
          end: '17:30',
          status: 'in_progress',
          subtasks: subs(['Session timeout', 'PIN screen masking', 'Biometric fallback', 'Transfer limits', 'Audit log export'], 4),
          team: img(['s06-02', 's06-03', 's06-04', 's06-05']),
          updated: const Duration(minutes: 5)),
      task(
          title: 'Design Tokens & Micro-animations',
          description: '5 of 12 interactive component states drafted',
          category: 'cat_design',
          project: 'Design System v2.4',
          priority: 'medium',
          day: 8,
          start: '09:00',
          end: '11:00',
          status: 'in_progress',
          subtasks: subs(
              ['Button', 'Input', 'Checkbox', 'Toggle', 'Chip', 'Tab bar', 'Card', 'Modal', 'Toast', 'Tooltip', 'Slider', 'Stepper'], 5),
          team: img(['s06-06', 's06-07', 's06-08', 's06-02']),
          updated: const Duration(minutes: 20)),
      task(
          title: 'App Store Screenshots & Video',
          description: '1 of 6 localized video variants exported',
          category: 'cat_design',
          project: 'Q4 Launch Campaign',
          priority: 'low',
          day: 12,
          start: '13:00',
          end: '15:00',
          status: 'in_progress',
          subtasks: subs(['English', 'Indonesian', 'Japanese', 'Spanish', 'German', 'French'], 1),
          team: img(['s06-03', 's06-04', 's06-05', 's06-07']),
          updated: const Duration(minutes: 40)),
      task(
          title: 'Cloud Datastore Latency Fix',
          description: 'All 8 database read replicas verified',
          category: 'cat_work',
          project: 'Sprint 38',
          priority: 'medium',
          day: -1,
          start: '14:00',
          end: '16:15',
          status: 'done',
          subtasks: subs(['Profile slow queries', 'Add read replicas', 'Tune connection pool', 'Verify replicas'], 4),
          team: img(['s06-08', 's06-06']),
          completedAt: at(-1, 16, 15),
          updated: const Duration(hours: 1)),
      // ---- Home: On Going (in progress, next due dates)
      task(
          title: 'Mobile App Design',
          description: 'Design the core mobile screens and hand them over to engineering.',
          category: 'cat_design',
          project: 'FlowTask',
          priority: 'medium',
          day: 1,
          start: '10:00',
          end: '12:00',
          status: 'in_progress',
          subtasks: subs(['Wireframe review', 'Onboarding', 'Home', 'Calendar', 'Task list', 'Add task', 'Task details', 'Profile',
              'Visual polish', 'Handoff'], 1),
          team: img(['home-03', 'home-04', 's05-02', 's05-03', 's05-04']),
          updated: const Duration(days: 1)),
      task(
          title: 'Dashboard UI',
          description: 'Build the analytics dashboard cards and progress states.',
          category: 'cat_design',
          project: 'FlowTask',
          priority: 'medium',
          day: 2,
          start: '14:30',
          end: '16:00',
          status: 'in_progress',
          subtasks: subs(['Card layout', 'Progress states', 'Charts', 'Empty states', 'QA review'], 4),
          team: img(['home-05', 'home-06', 's05-05', 's05-06']),
          updated: const Duration(days: 1, hours: 2)),
      task(
          title: 'UX Research',
          description: 'Synthesize interviews and share the key insights with the team.',
          category: 'cat_work',
          project: 'Research',
          priority: 'medium',
          day: 3,
          start: '16:00',
          end: '17:00',
          status: 'in_progress',
          subtasks: subs(['Recruit', 'Script', 'Interview 1', 'Interview 2', 'Interview 3', 'Interview 4', 'Notes', 'Affinity map',
              'Insights report', 'Share summary'], 9),
          team: img(['home-07', 'home-08', 's05-07']),
          updated: const Duration(days: 1, hours: 4)),
      task(
          title: 'Design System',
          description: 'Audit tokens and clean up shared components.',
          category: 'cat_design',
          project: 'UI Kit',
          priority: 'medium',
          day: 5,
          start: '11:00',
          end: '12:30',
          status: 'in_progress',
          subtasks: subs(['Token audit', 'Component cleanup'], 1),
          team: img(['home-09', 'home-10', 's07-00', 's07-01', 's07-02', 's08-00']),
          updated: const Duration(days: 1, hours: 6)),
      // ---- Home: Today Task
      task(
          title: 'Client Wireframe Review',
          description: 'Walk the client through the latest wireframes and collect feedback.',
          category: 'cat_meeting',
          project: 'FlowTask',
          priority: 'medium',
          day: 0,
          start: '10:00',
          end: '11:00',
          status: 'todo',
          subtasks: subs(['Prepare slides', 'Review notes'], 0),
          team: img(['s05-02', 's05-03', 'home-03', 'home-04', 'home-05']),
          updated: const Duration(days: 2)),
      task(
          title: 'Design System Sync',
          description: 'Weekly sync on tokens, components and open questions.',
          category: 'cat_meeting',
          project: 'Internal',
          priority: 'low',
          day: 0,
          start: '13:00',
          end: '14:00',
          status: 'done',
          subtasks: subs(['Agenda', 'Meeting notes'], 2),
          team: img(['s05-04', 's05-05', 'home-06']),
          completedAt: at(0, 13, 55),
          updated: const Duration(days: 2, hours: 1)),
      task(
          title: 'Prototype Usability Test',
          description: 'Run moderated sessions on the onboarding prototype.',
          category: 'cat_work',
          project: 'Research',
          priority: 'high',
          day: 0,
          start: '15:30',
          end: '16:30',
          status: 'todo',
          subtasks: subs(['Test script', 'Participant session'], 0),
          team: img(['s05-06', 's05-07', 'home-07', 'home-08', 'home-09', 'home-10']),
          updated: const Duration(days: 2, hours: 2)),
      task(
          title: 'Update Iconography Set',
          description: 'Export the refreshed icon set as SVG for the UI kit.',
          category: 'cat_design',
          project: 'UI Kit',
          priority: 'low',
          day: 0,
          start: '17:00',
          end: '17:45',
          status: 'todo',
          subtasks: subs(['Audit icons', 'Export SVG'], 0),
          team: img(['home-05', 'home-06']),
          updated: const Duration(days: 2, hours: 3)),

      // ---- Extra demo data: fills every filter, date and chart
      task(
          title: 'Quarterly Roadmap Workshop',
          description: 'Align the team on priorities for the next quarter.',
          category: 'cat_meeting',
          project: 'Roadmap',
          priority: 'medium',
          day: 0,
          start: '08:30',
          end: '09:30',
          status: 'todo',
          subtasks: subs(['Collect input', 'Prepare board', 'Run workshop'], 0),
          team: img(['home-01', 'home-02', 'home-03']),
          updated: const Duration(days: 2, hours: 4)),
      task(
          title: 'Weekly Team Standup',
          description: 'Quick round on blockers and this week’s focus.',
          category: 'cat_meeting',
          project: 'Internal',
          priority: 'low',
          day: 0,
          start: '09:00',
          end: '09:15',
          status: 'done',
          subtasks: subs(['Update board', 'Share notes'], 2),
          team: img(['s05-01', 's05-02']),
          completedAt: at(0, 9, 20),
          updated: const Duration(days: 2, hours: 5)),
      task(
          title: 'Refine Onboarding Flow',
          description: 'Tighten the first-run experience and remove friction.',
          category: 'cat_design',
          project: 'FlowTask',
          priority: 'high',
          day: 0,
          start: '11:30',
          end: '12:30',
          status: 'in_progress',
          subtasks: subs(['Audit steps', 'Rewrite copy', 'Prototype', 'Handoff'], 2),
          team: img(['home-04', 'home-05', 'home-06']),
          updated: const Duration(days: 2, hours: 6)),
      task(
          title: 'Analytics Event Setup',
          description: 'Instrument the core funnel events for the dashboard.',
          category: 'cat_work',
          project: 'Sprint 38',
          priority: 'medium',
          day: 0,
          start: '14:00',
          end: '15:00',
          status: 'todo',
          subtasks: subs(['Event map', 'SDK setup', 'Verify in staging'], 0),
          team: img(['s06-01', 's06-02']),
          updated: const Duration(days: 2, hours: 7)),
      task(
          title: 'Inbox & Notification Triage',
          description: 'Clear the queue and flag anything that needs a reply.',
          category: 'cat_personal',
          project: 'Personal',
          priority: 'low',
          day: 0,
          start: '18:00',
          end: '18:30',
          status: 'todo',
          subtasks: subs(['Archive newsletters', 'Reply to invites'], 0),
          team: img(['home-07']),
          updated: const Duration(days: 3)),
      task(
          title: 'Competitor Teardown',
          description: 'Compare onboarding patterns across similar products.',
          category: 'cat_work',
          project: 'Research',
          priority: 'low',
          day: 0,
          start: '19:00',
          end: '20:00',
          status: 'done',
          subtasks: subs(['Pick 5 apps', 'Capture flows', 'Write summary'], 3),
          team: img(['home-08', 'home-09']),
          completedAt: at(0, 19, 50),
          updated: const Duration(days: 3, hours: 1)),
      task(
          title: 'Payment Gateway Integration',
          description: 'Finish the sandbox flow and verify settlement callbacks.',
          category: 'cat_work',
          project: 'Fintech Revamp',
          priority: 'high',
          day: -1,
          start: '10:00',
          end: '12:00',
          status: 'done',
          subtasks: subs(['Sandbox keys', 'Charge flow', 'Webhooks', 'Settlement', 'QA'], 5),
          team: img(['s06-03', 's06-04', 's06-05']),
          completedAt: at(-1, 12, 10),
          updated: const Duration(days: 3, hours: 2)),
      task(
          title: 'Accessibility Audit',
          description: 'Check contrast, labels and keyboard paths on core screens.',
          category: 'cat_design',
          project: 'UI Kit',
          priority: 'medium',
          day: -2,
          start: '13:00',
          end: '15:00',
          status: 'done',
          subtasks: subs(['Contrast', 'Labels', 'Focus order', 'Report'], 4),
          team: img(['s06-06', 's06-07']),
          completedAt: at(-2, 15, 5),
          updated: const Duration(days: 3, hours: 3)),
      task(
          title: 'Stakeholder Interview',
          description: 'Capture expectations from the operations team.',
          category: 'cat_meeting',
          project: 'Research',
          priority: 'low',
          day: -3,
          start: '11:00',
          end: '11:45',
          status: 'done',
          subtasks: subs(['Questions', 'Interview', 'Notes'], 3),
          team: img(['s05-03', 's05-04']),
          completedAt: at(-3, 11, 45),
          updated: const Duration(days: 3, hours: 4)),
      task(
          title: 'Marketing Landing Page',
          description: 'Build the launch page with the new visual language.',
          category: 'cat_design',
          project: 'Q4 Launch Campaign',
          priority: 'medium',
          day: 1,
          start: '09:00',
          end: '11:00',
          status: 'todo',
          subtasks: subs(['Hero', 'Features', 'Pricing', 'FAQ'], 0),
          team: img(['s08-01', 's08-02', 's08-03']),
          updated: const Duration(days: 3, hours: 5)),
      task(
          title: 'API Contract Review',
          description: 'Agree on request/response shapes with the backend team.',
          category: 'cat_work',
          project: 'Sprint 38',
          priority: 'high',
          day: 1,
          start: '15:00',
          end: '16:00',
          status: 'in_progress',
          subtasks: subs(['Endpoints', 'Error codes', 'Pagination'], 1),
          team: img(['s08-04', 's08-05']),
          updated: const Duration(days: 3, hours: 6)),
      task(
          title: 'Personal Finance Review',
          description: 'Monthly budget check and subscription cleanup.',
          category: 'cat_personal',
          project: 'Personal',
          priority: 'low',
          day: 1,
          start: '20:00',
          end: '20:30',
          status: 'todo',
          subtasks: subs(['Budget', 'Subscriptions'], 0),
          team: img(['home-10']),
          updated: const Duration(days: 4)),
      task(
          title: 'Motion Spec Handoff',
          description: 'Document durations, curves and reduced-motion behaviour.',
          category: 'cat_design',
          project: 'Design System v2.4',
          priority: 'medium',
          day: 2,
          start: '10:00',
          end: '11:00',
          status: 'in_progress',
          subtasks: subs(['Durations', 'Curves', 'Reduced motion'], 2),
          team: img(['s08-06', 's08-07']),
          updated: const Duration(days: 4, hours: 1)),
      task(
          title: 'Customer Feedback Triage',
          description: 'Group recent feedback into themes and priorities.',
          category: 'cat_work',
          project: 'Research',
          priority: 'medium',
          day: 2,
          start: '13:30',
          end: '14:30',
          status: 'todo',
          subtasks: subs(['Export', 'Tag themes', 'Prioritise', 'Share'], 0),
          team: img(['s09-01', 's09-02']),
          updated: const Duration(days: 4, hours: 2)),
      task(
          title: 'Team Retrospective',
          description: 'Reflect on the sprint and agree on next changes.',
          category: 'cat_meeting',
          project: 'Internal',
          priority: 'low',
          day: 3,
          start: '16:00',
          end: '17:00',
          status: 'todo',
          subtasks: subs(['What went well', 'What to improve', 'Actions'], 0),
          team: img(['home-01', 'home-02', 'home-03', 'home-04']),
          updated: const Duration(days: 4, hours: 3)),
      task(
          title: 'Design QA with Engineering',
          description: 'Walk through spacing and states on the built screens.',
          category: 'cat_design',
          project: 'FlowTask',
          priority: 'high',
          day: 4,
          start: '11:00',
          end: '12:00',
          status: 'in_progress',
          subtasks: subs(['Spacing', 'States', 'Assets', 'Sign-off'], 2),
          team: img(['home-05', 'home-06', 'home-07']),
          updated: const Duration(days: 4, hours: 4)),
      task(
          title: 'Localization Strings Audit',
          description: 'Find hardcoded copy and prepare strings for translation.',
          category: 'cat_work',
          project: 'Q4 Launch Campaign',
          priority: 'low',
          day: 4,
          start: '14:00',
          end: '15:00',
          status: 'todo',
          subtasks: subs(['Scan', 'Extract', 'Review'], 0),
          team: img(['s05-05', 's05-06']),
          updated: const Duration(days: 5)),
      task(
          title: 'Investor Deck Polish',
          description: 'Final pass on narrative and charts before the meeting.',
          category: 'cat_design',
          project: 'Q4 Launch Campaign',
          priority: 'high',
          day: 5,
          start: '09:30',
          end: '11:00',
          status: 'in_progress',
          subtasks: subs(['Story', 'Charts', 'Design', 'Rehearse', 'Export'], 3),
          team: img(['home-08', 'home-09', 's06-02']),
          updated: const Duration(days: 5, hours: 1)),
      task(
          title: 'Repository Cleanup',
          description: 'Remove stale branches and tidy the project structure.',
          category: 'cat_work',
          project: 'Sprint 38',
          priority: 'medium',
          day: 6,
          start: '17:00',
          end: '18:00',
          status: 'todo',
          subtasks: subs(['Branches', 'Docs', 'Dependencies'], 0),
          team: img(['s06-08']),
          updated: const Duration(days: 5, hours: 2)),
      task(
          title: 'Weekend Reading: Design Psychology',
          description: 'Finish the chapter on cognitive load and note takeaways.',
          category: 'cat_personal',
          project: 'Personal',
          priority: 'low',
          day: 6,
          start: '20:00',
          end: '21:00',
          status: 'todo',
          subtasks: subs(['Read', 'Notes'], 0),
          team: img(['home-10']),
          updated: const Duration(days: 5, hours: 3)),
      task(
          title: 'Sprint Planning',
          description: 'Size the backlog and commit to the next sprint goal.',
          category: 'cat_meeting',
          project: 'Sprint 38',
          priority: 'medium',
          day: 7,
          start: '09:00',
          end: '10:30',
          status: 'todo',
          subtasks: subs(['Backlog', 'Estimates', 'Goal', 'Commit'], 0),
          team: img(['home-01', 'home-02', 'home-03', 'home-04']),
          updated: const Duration(days: 5, hours: 4)),
      task(
          title: 'Notification Copy Review',
          description: 'Make reminder and push copy clearer and shorter.',
          category: 'cat_design',
          project: 'FlowTask',
          priority: 'low',
          day: 8,
          start: '15:00',
          end: '15:45',
          status: 'todo',
          subtasks: subs(['Reminders', 'Push', 'Empty states'], 0),
          team: img(['s05-01', 's05-02']),
          updated: const Duration(days: 6)),
      task(
          title: 'Security Checklist Review',
          description: 'Verify authentication, storage and export safeguards.',
          category: 'cat_work',
          project: 'Fintech Revamp',
          priority: 'high',
          day: 9,
          start: '10:00',
          end: '11:30',
          status: 'todo',
          subtasks: subs(['Auth', 'Storage', 'Export', 'Sign-off'], 0),
          team: img(['s06-03', 's06-04']),
          updated: const Duration(days: 6, hours: 1)),
      task(
          title: 'Portfolio Update',
          description: 'Add the latest case study and refresh the summary.',
          category: 'cat_personal',
          project: 'Personal',
          priority: 'low',
          day: 10,
          start: '19:00',
          end: '20:00',
          status: 'todo',
          subtasks: subs(['Case study', 'Screens', 'Copy'], 0),
          team: img(['home-09']),
          updated: const Duration(days: 6, hours: 2)),
      task(
          title: 'Onboarding Metrics Review',
          description: 'Check drop-off and decide what to test next.',
          category: 'cat_work',
          project: 'Research',
          priority: 'medium',
          day: 12,
          start: '13:00',
          end: '14:00',
          status: 'todo',
          subtasks: subs(['Funnel', 'Drop-off', 'Hypothesis'], 0),
          team: img(['s09-01', 's09-02']),
          updated: const Duration(days: 6, hours: 3)),
      task(
          title: 'Release Candidate Smoke Test',
          description: 'Run the critical paths on the release candidate build.',
          category: 'cat_work',
          project: 'Sprint 38',
          priority: 'high',
          day: 14,
          start: '10:00',
          end: '12:00',
          status: 'todo',
          subtasks: subs(['Install', 'Login', 'Create task', 'Calendar', 'Profile'], 0),
          team: img(['home-01', 'home-02', 'home-03']),
          updated: const Duration(days: 6, hours: 4)),
    ];

    // Completion history for the profile charts. The two done tasks on
    // today/yesterday are logged from their own completedAt below.
    final log = <Map<String, dynamic>>[];
    void logAt(int daysAgo, int count) {
      for (var i = 0; i < count; i++) {
        final at = today.subtract(Duration(days: daysAgo)).add(Duration(hours: 9 + (i * 7) % 9, minutes: (i * 17) % 60));
        log.add({'userId': userId, 'taskId': 'history', 'at': at.toIso8601String()});
      }
    }

    const thisWeek = [1, 2, 1, 8, 12]; // 6..2 days ago
    for (var i = 0; i < thisWeek.length; i++) {
      logAt(6 - i, thisWeek[i]);
    }
    const lastWeek = [3, 4, 2, 3, 4, 3, 3]; // 13..7 days ago
    for (var i = 0; i < lastWeek.length; i++) {
      logAt(13 - i, lastWeek[i]);
    }
    for (final t in tasks) {
      if (t.status == 'done' && t.completedAt != null) {
        log.add({'userId': userId, 'taskId': t.id, 'at': t.completedAt});
      }
    }

    return (tasks: tasks, log: log);
  }
}
