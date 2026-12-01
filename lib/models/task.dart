class Subtask {
  final String id;
  final String title;
  final bool done;

  const Subtask({required this.id, required this.title, this.done = false});

  Subtask copyWith({String? id, String? title, bool? done}) => Subtask(
        id: id ?? this.id,
        title: title ?? this.title,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory Subtask.fromJson(Map<String, dynamic> json) => Subtask(
        id: json['id'] as String,
        title: json['title'] as String,
        done: json['done'] as bool? ?? false,
      );
}

class TaskItem {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String? categoryId;
  final String? project;
  final String priority; // low | medium | high
  final String date; // yyyy-MM-dd
  final String? startTime; // HH:mm
  final String? endTime; // HH:mm
  final String status; // todo | in_progress | done
  final List<Subtask> subtasks;
  final List<String> assignees;
  final int? reminderMinutes;
  final String? completedAt;
  final String createdAt;
  final String updatedAt;

  const TaskItem({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.categoryId,
    this.project,
    required this.priority,
    required this.date,
    this.startTime,
    this.endTime,
    required this.status,
    this.subtasks = const [],
    this.assignees = const [],
    this.reminderMinutes,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  double get progress {
    if (subtasks.isEmpty) return status == 'done' ? 1.0 : 0.0;
    final doneCount = subtasks.where((s) => s.done).length;
    return doneCount / subtasks.length;
  }

  int get progressPercent => (progress * 100).round();

  TaskItem copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    bool clearDescription = false,
    String? categoryId,
    bool clearCategoryId = false,
    String? project,
    bool clearProject = false,
    String? priority,
    String? date,
    String? startTime,
    bool clearStartTime = false,
    String? endTime,
    bool clearEndTime = false,
    String? status,
    List<Subtask>? subtasks,
    List<String>? assignees,
    int? reminderMinutes,
    bool clearReminderMinutes = false,
    String? completedAt,
    bool clearCompletedAt = false,
    String? createdAt,
    String? updatedAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: clearDescription ? null : (description ?? this.description),
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      project: clearProject ? null : (project ?? this.project),
      priority: priority ?? this.priority,
      date: date ?? this.date,
      startTime: clearStartTime ? null : (startTime ?? this.startTime),
      endTime: clearEndTime ? null : (endTime ?? this.endTime),
      status: status ?? this.status,
      subtasks: subtasks ?? this.subtasks,
      assignees: assignees ?? this.assignees,
      reminderMinutes:
          clearReminderMinutes ? null : (reminderMinutes ?? this.reminderMinutes),
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'description': description,
        'categoryId': categoryId,
        'project': project,
        'priority': priority,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'status': status,
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
        'assignees': assignees,
        'reminderMinutes': reminderMinutes,
        'completedAt': completedAt,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String,
        userId: json['userId'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        categoryId: json['categoryId'] as String?,
        project: json['project'] as String?,
        priority: json['priority'] as String? ?? 'medium',
        date: json['date'] as String,
        startTime: json['startTime'] as String?,
        endTime: json['endTime'] as String?,
        status: json['status'] as String? ?? 'todo',
        subtasks: (json['subtasks'] as List<dynamic>? ?? [])
            .map((e) => Subtask.fromJson(e as Map<String, dynamic>))
            .toList(),
        assignees: (json['assignees'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        reminderMinutes: json['reminderMinutes'] as int?,
        completedAt: json['completedAt'] as String?,
        createdAt: json['createdAt'] as String,
        updatedAt: json['updatedAt'] as String,
      );
}
