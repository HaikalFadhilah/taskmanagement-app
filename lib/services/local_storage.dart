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

  Future<void> _ensureSeeded() async {
    if (_prefs.getBool(_seededKey) ?? false) return;

    final now = DateTime.now();
    final userId = newId();
    final user = User(
      id: userId,
      name: 'Meifta Fauziyah',
      email: 'meifta@flowtask.app',
      passwordHash: hashPassword('password123'),
      avatar: 'assets/images/home-01.jpg',
      theme: 'light',
      createdAt: now.subtract(const Duration(days: 30)).toIso8601String(),
    );

    final categories = [
      const Category(id: 'cat_work', name: 'Work', color: '#332B9A'),
      const Category(id: 'cat_personal', name: 'Personal', color: '#22C55E'),
      const Category(id: 'cat_design', name: 'Design', color: '#6C63E0'),
      const Category(id: 'cat_meeting', name: 'Meeting', color: '#F59E0B'),
    ];

    String d(DateTime dt) =>
        '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    String iso(DateTime dt) => dt.toIso8601String();
    final today = DateTime(now.year, now.month, now.day);

    final tasks = <TaskItem>[
      TaskItem(
        id: newId(),
        userId: userId,
        title: 'Mobile App Design',
        description: 'Finalize mobile app screens and interaction flow.',
        categoryId: 'cat_design',
        project: 'FlowTask',
        priority: 'high',
        date: d(today.add(const Duration(days: 1))),
        startTime: '10:00',
        endTime: '11:30',
        status: 'in_progress',
        subtasks: [
          Subtask(id: newId(), title: 'Wireframe review', done: true),
          Subtask(id: newId(), title: 'Visual polish', done: false),
          Subtask(id: newId(), title: 'Handoff prep', done: false),
        ],
        assignees: const ['assets/images/home-02.jpg', 'assets/images/home-03.jpg'],
        reminderMinutes: 15,
        createdAt: iso(now.subtract(const Duration(days: 2))),
        updatedAt: iso(now.subtract(const Duration(hours: 3))),
      ),
      TaskItem(
        id: newId(),
        userId: userId,
        title: 'Dashboard UI',
        description: 'Improve dashboard cards and spacing consistency.',
        categoryId: 'cat_design',
        project: 'FlowTask',
        priority: 'medium',
        date: d(today.add(const Duration(days: 2))),
        startTime: '14:30',
        endTime: '16:00',
        status: 'in_progress',
        subtasks: [
          Subtask(id: newId(), title: 'Card layout', done: true),
          Subtask(id: newId(), title: 'Progress states', done: true),
          Subtask(id: newId(), title: 'QA review', done: false),
          Subtask(id: newId(), title: 'Final tweaks', done: true),
          Subtask(id: newId(), title: 'Export assets', done: false),
        ],
        assignees: const ['assets/images/home-04.jpg', 'assets/images/home-05.jpg'],
        reminderMinutes: 30,
        createdAt: iso(now.subtract(const Duration(days: 3))),
        updatedAt: iso(now.subtract(const Duration(hours: 5))),
      ),
      TaskItem(
        id: newId(),
        userId: userId,
        title: 'UX Research',
        description: 'Synthesize interview notes and usability findings.',
        categoryId: 'cat_work',
        project: 'Research',
        priority: 'low',
        date: d(today.add(const Duration(days: 3))),
        startTime: '16:00',
        endTime: '17:00',
        status: 'in_progress',
        subtasks: [
          Subtask(id: newId(), title: 'Interview notes', done: true),
          Subtask(id: newId(), title: 'Affinity map', done: true),
          Subtask(id: newId(), title: 'Insights report', done: true),
          Subtask(id: newId(), title: 'Share summary', done: false),
        ],
        assignees: const ['assets/images/home-06.jpg', 'assets/images/home-07.jpg'],
        createdAt: iso(now.subtract(const Duration(days: 4))),
        updatedAt: iso(now.subtract(const Duration(hours: 8))),
      ),
      TaskItem(
        id: newId(),
        userId: userId,
        title: 'Design System',
        description: 'Audit tokens and component variants.',
        categoryId: 'cat_design',
        project: 'UI Kit',
        priority: 'medium',
        date: d(today.add(const Duration(days: 5))),
        startTime: '11:00',
        endTime: '12:00',
        status: 'in_progress',
        subtasks: [
          Subtask(id: newId(), title: 'Token audit', done: true),
          Subtask(id: newId(), title: 'Component cleanup', done: false),
        ],
        assignees: const ['assets/images/home-08.jpg', 'assets/images/home-09.jpg'],
        createdAt: iso(now.subtract(const Duration(days: 5))),
        updatedAt: iso(now.subtract(const Duration(hours: 12))),
      ),
      TaskItem(
        id: newId(),
        userId: userId,
        title: 'Client Wireframe Review',
        description: 'Review wireframes with the client and collect feedback.',
        categoryId: 'cat_meeting',
        project: 'FlowTask',
        priority: 'high',
        date: d(today),
        startTime: '10:00',
        endTime: '11:00',
        status: 'todo',
        subtasks: [
          Subtask(id: newId(), title: 'Prepare slides', done: false),
          Subtask(id: newId(), title: 'Review notes', done: false),
        ],
        assignees: const ['assets/images/home-02.jpg'],
        reminderMinutes: 15,
        createdAt: iso(now.subtract(const Duration(days: 1))),
        updatedAt: iso(now.subtract(const Duration(hours: 2))),
      ),
      TaskItem(
        id: newId(),
        userId: userId,
        title: 'Design System Sync',
        description: 'Sync with team on component naming and usage.',
        categoryId: 'cat_work',
        project: 'Internal',
        priority: 'medium',
        date: d(today),
        startTime: '13:00',
        endTime: '14:00',
        status: 'done',
        subtasks: [
          Subtask(id: newId(), title: 'Agenda', done: true),
          Subtask(id: newId(), title: 'Meeting notes', done: true),
        ],
        assignees: const ['assets/images/home-03.jpg', 'assets/images/home-04.jpg'],
        completedAt: iso(today.add(const Duration(hours: 14))),
        createdAt: iso(now.subtract(const Duration(days: 1))),
        updatedAt: iso(today.add(const Duration(hours: 14))),
      ),
      TaskItem(
        id: newId(),
        userId: userId,
        title: 'Prototype Usability Test',
        description: 'Run quick usability checks on the prototype.',
        categoryId: 'cat_design',
        project: 'Research',
        priority: 'medium',
        date: d(today),
        startTime: '15:30',
        endTime: '16:30',
        status: 'todo',
        subtasks: [
          Subtask(id: newId(), title: 'Test script', done: true),
          Subtask(id: newId(), title: 'Participant session', done: false),
        ],
        assignees: const ['assets/images/home-05.jpg'],
        reminderMinutes: 15,
        createdAt: iso(now.subtract(const Duration(days: 1))),
        updatedAt: iso(now.subtract(const Duration(hours: 1))),
      ),
      TaskItem(
        id: newId(),
        userId: userId,
        title: 'Update Iconography Set',
        description: 'Refresh icon set for consistency.',
        categoryId: 'cat_design',
        project: 'UI Kit',
        priority: 'low',
        date: d(today),
        startTime: '17:00',
        endTime: '17:45',
        status: 'todo',
        subtasks: const [],
        assignees: const ['assets/images/home-06.jpg'],
        createdAt: iso(now.subtract(const Duration(days: 2))),
        updatedAt: iso(now.subtract(const Duration(hours: 1))),
      ),
    ];

    await saveUsers([user]);
    await saveCategories(categories);
    await saveTasks(tasks);
    await _prefs.setBool(_seededKey, true);
  }
}
