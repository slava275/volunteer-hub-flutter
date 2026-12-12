import 'package:cloud_firestore/cloud_firestore.dart';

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
    this.createdBy,
    this.updatedAt,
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
  final String? createdBy;
  final DateTime? updatedAt;

  factory TaskModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return TaskModel.fromMap(doc.id, data);
  }

  factory TaskModel.fromMap(String id, Map<String, dynamic> map) {
    return TaskModel(
      id: id,
      eventId: (map['eventId'] as String?) ?? '',
      eventTitle: (map['eventTitle'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      location: (map['location'] as String?) ?? '',
      priority: _parsePriority(map['priority'] as String?),
      status: _parseStatus(map['status'] as String?),
      deadline: _parseDateTime(map['deadline']) ?? DateTime.now(),
      assigneeId: map['assigneeId'] as String?,
      assigneeName: map['assigneeName'] as String?,
      assigneeAvatarUrl: map['assigneeAvatarUrl'] as String?,
      completedAtLabel: map['completedAtLabel'] as String?,
      createdBy: map['createdBy'] as String?,
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'eventTitle': eventTitle,
      'title': title,
      'description': description,
      'location': location,
      'priority': priority.name,
      'status': status.name,
      'deadline': Timestamp.fromDate(deadline),
      'assigneeId': assigneeId,
      'assigneeName': assigneeName,
      'assigneeAvatarUrl': assigneeAvatarUrl,
      'completedAtLabel': completedAtLabel,
      if (createdBy != null) 'createdBy': createdBy,
      'updatedAt': Timestamp.fromDate(updatedAt ?? DateTime.now()),
    };
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static TaskPriority _parsePriority(String? value) {
    for (final p in TaskPriority.values) {
      if (p.name == value) return p;
    }
    return TaskPriority.medium;
  }

  static TaskStatus _parseStatus(String? value) {
    for (final s in TaskStatus.values) {
      if (s.name == value) return s;
    }
    return TaskStatus.todo;
  }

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
    String? createdBy,
    DateTime? updatedAt,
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
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
