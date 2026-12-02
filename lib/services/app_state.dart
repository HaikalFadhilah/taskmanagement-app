import 'package:flutter/foundation.dart' hide Category;

import '../models/category.dart';
import '../models/task.dart';
import '../models/user.dart';
import 'local_storage.dart';

class AppState extends ChangeNotifier {
  final LocalStorage storage;
  User? currentUser;
  List<Category> categories = [];
  List<TaskItem> tasks = [];
  bool initialized = false;

  AppState(this.storage);

  Future<void> init() async {
    categories = storage.getCategories();
    final sessionId = storage.sessionUserId;
    if (sessionId != null) {
      currentUser = storage.getUserById(sessionId);
    }
    if (currentUser != null) {
      await storage.seedDemoForUser(currentUser!.id);
      tasks = storage.getTasksForUser(currentUser!.id);
    }
    initialized = true;
    notifyListeners();
  }

  bool get isLoggedIn => currentUser != null;
  bool get onboardingDone => storage.onboardingDone;

  Future<void> completeOnboarding() async {
    await storage.setOnboardingDone();
    notifyListeners();
  }

  Future<String?> login({
    required String email,
    required String password,
    required bool keepFocused,
  }) async {
    final user = storage.getUserByEmail(email);
    if (user == null) return 'Email tidak ditemukan.';
    if (user.passwordHash != storage.hashPassword(password)) {
      return 'Password salah.';
    }
    currentUser = user;
    await storage.seedDemoForUser(user.id);
    tasks = storage.getTasksForUser(user.id);
    categories = storage.getCategories();
    if (keepFocused) {
      await storage.setSessionUserId(user.id);
    } else {
      await storage.setSessionUserId(null);
    }
    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final existing = storage.getUserByEmail(email);
    if (existing != null) return 'Email sudah terdaftar.';
    final user = await storage.createUser(
      name: name,
      email: email,
      password: password,
    );
    await storage.seedDemoForUser(user.id);
    currentUser = user;
    tasks = storage.getTasksForUser(user.id);
    categories = storage.getCategories();
    await storage.setSessionUserId(user.id);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    await storage.setSessionUserId(null);
    currentUser = null;
    tasks = [];
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? avatar}) async {
    final user = currentUser;
    if (user == null) return;
    final updated = user.copyWith(name: name ?? user.name, avatar: avatar);
    await storage.updateUser(updated);
    currentUser = updated;
    notifyListeners();
  }

  Future<void> setTheme(String theme) async {
    final user = currentUser;
    if (user == null) return;
    final updated = user.copyWith(theme: theme);
    await storage.updateUser(updated);
    currentUser = updated;
    notifyListeners();
  }

  Future<void> refreshTasks() async {
    final user = currentUser;
    if (user == null) return;
    tasks = storage.getTasksForUser(user.id);
    notifyListeners();
  }

  Future<void> saveTask(TaskItem task) async {
    final before = tasks.where((t) => t.id == task.id).firstOrNull;
    final user = currentUser;
    if (user != null) {
      final wasDone = before?.status == 'done';
      final isDone = task.status == 'done';
      if (!wasDone && isDone) {
        await storage.addCompletion(user.id, task.id, DateTime.tryParse(task.completedAt ?? '') ?? DateTime.now());
      } else if (wasDone && !isDone) {
        await storage.removeCompletion(user.id, task.id);
      }
    }
    await storage.upsertTask(task);
    await refreshTasks();
  }

  List<DateTime> get completions => currentUser == null ? const [] : storage.getCompletions(currentUser!.id);

  Future<void> deleteTask(String taskId) async {
    await storage.deleteTask(taskId);
    await refreshTasks();
  }

  TaskItem normalizeTask(TaskItem task) {
    if (task.subtasks.isEmpty) return task;
    final doneCount = task.subtasks.where((s) => s.done).length;
    String status = task.status;
    String? completedAt = task.completedAt;
    if (doneCount == task.subtasks.length) {
      status = 'done';
      completedAt ??= DateTime.now().toIso8601String();
    } else if (doneCount > 0) {
      status = 'in_progress';
      completedAt = null;
    } else {
      if (status == 'done') status = 'todo';
      completedAt = null;
    }
    return task.copyWith(
      status: status,
      completedAt: completedAt,
      clearCompletedAt: completedAt == null,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  Future<void> toggleTaskDone(TaskItem task) async {
    final isDone = task.status == 'done';
    final now = DateTime.now().toIso8601String();
    final updated = task.copyWith(
      status: isDone ? 'todo' : 'done',
      completedAt: isDone ? null : now,
      clearCompletedAt: isDone,
      subtasks: task.subtasks
          .map((s) => s.copyWith(done: !isDone))
          .toList(),
      updatedAt: now,
    );
    await saveTask(normalizeTask(updated));
  }

  Future<void> toggleSubtask(TaskItem task, String subtaskId) async {
    final subtasks = task.subtasks
        .map((s) => s.id == subtaskId ? s.copyWith(done: !s.done) : s)
        .toList();
    final updated = task.copyWith(
      subtasks: subtasks,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await saveTask(normalizeTask(updated));
  }
}
