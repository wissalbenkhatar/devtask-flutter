// Socle (gelé après le tag v0-socle)

/// Cycle de vie d'une tâche : à faire -> en cours -> terminé.
enum TaskStatus { aFaire, enCours, termine }

enum TaskPriority { basse, moyenne, haute }

class Task {
  final String id;
  final String projectId;
  final String title;

  /// Id du membre affecté ; null = « Non affectée ».
  final String? assigneeId;
  final TaskPriority priority;
  final TaskStatus status;

  const Task({
    required this.id,
    required this.projectId,
    required this.title,
    this.assigneeId,
    this.priority = TaskPriority.moyenne,
    this.status = TaskStatus.aFaire,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'title': title,
    'assigneeId': assigneeId,
    'priority': priority.name,
    'status': status.name,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    projectId: json['projectId'] as String,
    title: json['title'] as String,
    assigneeId: json['assigneeId'] as String?,
    priority: TaskPriority.values.byName(json['priority'] as String),
    status: TaskStatus.values.byName(json['status'] as String),
  );

  /// [clearAssignee] = true remet l'affectation à null (« Non affectée »).
  Task copyWith({
    String? title,
    String? assigneeId,
    bool clearAssignee = false,
    TaskPriority? priority,
    TaskStatus? status,
  }) {
    return Task(
      id: id,
      projectId: projectId,
      title: title ?? this.title,
      assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
      priority: priority ?? this.priority,
      status: status ?? this.status,
    );
  }
}

/// Argument de la route /task-form.
/// [task] == null : création ; sinon : modification de cette tâche.
class TaskFormArgs {
  final String projectId;
  final Task? task;

  const TaskFormArgs(this.projectId, [this.task]);
}
