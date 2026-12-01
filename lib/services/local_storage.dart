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
  static const _seedVersion = 3;

  /// Seeds the demo account with the data shown in the design.
  /// Re-seeding (when [_seedVersion] grows) only replaces the demo account's
  /// own data; accounts people registered themselves are left untouched.
  Future<void> _ensureSeeded() async {
    if ((_prefs.getInt(_seedVersionKey) ?? 0) >= _seedVersion) return;

    final now = DateTime.now();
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
      theme: 'light',
      createdAt: ago(const Duration(days: 30)),
    ));

    const categories = [
      Category(id: 'cat_work', name: 'Work', color: '#332B9A'),
      Category(id: 'cat_personal', name: 'Personal', color: '#22C55E'),
      Category(id: 'cat_design', name: 'Design', color: '#6C63E0'),
      Category(id: 'cat_meeting', name: 'Meeting', color: '#F59E0B'),
    ];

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
    ];

    // Completion history: 26 in the last 7 days (peaks 8 and 12), 22 the week
    // before -> 48 completed, +18% (the numbers shown in the design).
    // The last two days hold the two done tasks above.
    final log = _readLog()..removeWhere((e) => e['userId'] == userId);
    void logAt(int daysAgo, int count, [String? taskId]) {
      for (var i = 0; i < count; i++) {
        final at = today.subtract(Duration(days: daysAgo)).add(Duration(hours: 9 + (i * 7) % 9, minutes: (i * 17) % 60));
        log.add({'userId': userId, 'taskId': taskId ?? 'history', 'at': at.toIso8601String()});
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
    final cloud = tasks.firstWhere((t) => t.title == 'Cloud Datastore Latency Fix');
    final sync = tasks.firstWhere((t) => t.title == 'Design System Sync');
    log.add({'userId': userId, 'taskId': cloud.id, 'at': cloud.completedAt});
    log.add({'userId': userId, 'taskId': sync.id, 'at': sync.completedAt});
    await _writeLog(log);

    final keep = getTasks().where((t) => t.userId != userId).toList();
    await saveUsers(users);
    if (getCategories().isEmpty) await saveCategories(categories.toList());
    await saveTasks([...keep, ...tasks]);
    await _prefs.setInt(_seedVersionKey, _seedVersion);
    await _prefs.setBool(_seededKey, true);
  }
}
