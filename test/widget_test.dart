import 'package:flowtask/services/app_state.dart';
import 'package:flowtask/services/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _loggedIn() async {
  SharedPreferences.setMockInitialValues({});
  final storage = await LocalStorage.create();
  final state = AppState(storage);
  await state.init();
  final err = await state.login(email: 'meifta@flowtask.app', password: 'password123', keepFocused: true);
  expect(err, isNull);
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('demo seed matches the design', () async {
    final s = await _loggedIn();
    expect(s.tasks, hasLength(38));
    final pct = {for (final t in s.tasks) t.title: t.progressPercent};
    expect(pct['Mobile App Design'], 10);
    expect(pct['Dashboard UI'], 80);
    expect(pct['UX Research'], 90);
    expect(pct['Design System'], 50);
    expect(s.completions, hasLength(53));
  });

  test('wrong password is rejected', () async {
    final s = await _loggedIn();
    await s.logout();
    expect(await s.login(email: 'meifta@flowtask.app', password: 'nope', keepFocused: false), isNotNull);
    expect(s.isLoggedIn, isFalse);
  });

  test('checking a task logs a completion, unchecking removes it', () async {
    final s = await _loggedIn();
    final task = s.tasks.firstWhere((t) => t.title == 'Client Wireframe Review');
    await s.toggleTaskDone(task);
    var now = s.tasks.firstWhere((t) => t.id == task.id);
    expect(now.status, 'done');
    expect(now.subtasks.every((x) => x.done), isTrue);
    expect(s.completions, hasLength(54));

    await s.toggleTaskDone(now);
    now = s.tasks.firstWhere((t) => t.id == task.id);
    expect(now.status, 'todo');
    expect(s.completions, hasLength(53));
  });

  test('subtasks drive the status', () async {
    final s = await _loggedIn();
    var t = s.tasks.firstWhere((t) => t.title == 'Design System'); // 1 of 2 done
    expect(t.status, 'in_progress');
    await s.toggleSubtask(t, t.subtasks.firstWhere((x) => !x.done).id);
    t = s.tasks.firstWhere((x) => x.id == t.id);
    expect(t.status, 'done');
    expect(t.completedAt, isNotNull);
    expect(s.completions, hasLength(54));
  });

  test('deleting a task keeps the completion history', () async {
    final s = await _loggedIn();
    final done = s.tasks.firstWhere((t) => t.title == 'Cloud Datastore Latency Fix');
    await s.deleteTask(done.id);
    expect(s.tasks.any((t) => t.id == done.id), isFalse);
    expect(s.completions, hasLength(53));
  });
}
