enum TaskPriority { low, medium, high }

enum TaskStatus { todo, inProgress, done }

class TaskModel {
  const TaskModel({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.title,
    required this.description,
    required this.location,
    required this.priority,
    required this.status,
    required this.deadline,
    this.assigneeId,
    this.assigneeName,
    this.assigneeAvatarUrl,
    this.completedAtLabel,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final String title;
  final String description;
  final String location;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime deadline;
  final String? assigneeId;
  final String? assigneeName;
  final String? assigneeAvatarUrl;
  final String? completedAtLabel;

  TaskModel copyWith({
    String? id,
    String? eventId,
    String? eventTitle,
    String? title,
    String? description,
    String? location,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? deadline,
    String? assigneeId,
    String? assigneeName,
    String? assigneeAvatarUrl,
    String? completedAtLabel,
  }) {
    return TaskModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      deadline: deadline ?? this.deadline,
      assigneeId: assigneeId ?? this.assigneeId,
      assigneeName: assigneeName ?? this.assigneeName,
      assigneeAvatarUrl: assigneeAvatarUrl ?? this.assigneeAvatarUrl,
      completedAtLabel: completedAtLabel ?? this.completedAtLabel,
    );
  }
}
