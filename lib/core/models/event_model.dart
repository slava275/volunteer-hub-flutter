import 'package:cloud_firestore/cloud_firestore.dart';

enum EventStatus { active, planned, completed, cancelled }

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.location,
    required this.status,
    required this.maxVolunteers,
    this.minAge = 18,
    this.locationDetails = '',
    this.safetyInstructions = '',
    this.coverImageUrl,
    this.coordinatorName = 'Олена Ковальчук',
    this.coordinatorPhone = '+38 (044) 234-56-78',
    this.participantIds = const [],
    this.summaryNote,
    this.createdBy,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String location;
  final String locationDetails;
  final String safetyInstructions;
  final EventStatus status;
  final int maxVolunteers;
  final int minAge;
  final String? coverImageUrl;
  final String coordinatorName;
  final String coordinatorPhone;
  final List<String> participantIds;
  final String? summaryNote;
  final String? createdBy;
  final DateTime? updatedAt;

  int get participantsCount => participantIds.length;

  double get quotaProgress => maxVolunteers <= 0
      ? 0
      : (participantsCount / maxVolunteers).clamp(0.0, 1.0);

  factory EventModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return EventModel.fromMap(doc.id, data);
  }

  factory EventModel.fromMap(String id, Map<String, dynamic> map) {
    return EventModel(
      id: id,
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Гуманітарна логістика',
      description: (map['description'] as String?) ?? '',
      startDate: _parseDateTime(map['startDate']) ?? DateTime.now(),
      endDate:
          _parseDateTime(map['endDate']) ??
          DateTime.now().add(const Duration(hours: 4)),
      location: (map['location'] as String?) ?? '',
      locationDetails: (map['locationDetails'] as String?) ?? '',
      safetyInstructions: (map['safetyInstructions'] as String?) ?? '',
      status: _parseStatus(map['status'] as String?),
      maxVolunteers: (map['maxVolunteers'] as num?)?.toInt() ?? 20,
      minAge: (map['minAge'] as num?)?.toInt() ?? 18,
      coverImageUrl: map['coverImageUrl'] as String?,
      coordinatorName: (map['coordinatorName'] as String?) ?? 'Олена Ковальчук',
      coordinatorPhone:
          (map['coordinatorPhone'] as String?) ?? '+38 (044) 234-56-78',
      participantIds: (map['participantIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      summaryNote: map['summaryNote'] as String?,
      createdBy: map['createdBy'] as String?,
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'description': description,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'location': location,
      'locationDetails': locationDetails,
      'safetyInstructions': safetyInstructions,
      'status': status.name,
      'maxVolunteers': maxVolunteers,
      'minAge': minAge,
      'coverImageUrl': coverImageUrl,
      'coordinatorName': coordinatorName,
      'coordinatorPhone': coordinatorPhone,
      'participantIds': participantIds,
      'summaryNote': summaryNote,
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

  static EventStatus _parseStatus(String? value) {
    for (final s in EventStatus.values) {
      if (s.name == value) return s;
    }
    return EventStatus.planned;
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    String? location,
    String? locationDetails,
    String? safetyInstructions,
    EventStatus? status,
    int? maxVolunteers,
    int? minAge,
    String? coverImageUrl,
    String? coordinatorName,
    String? coordinatorPhone,
    List<String>? participantIds,
    String? summaryNote,
    String? createdBy,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      location: location ?? this.location,
      locationDetails: locationDetails ?? this.locationDetails,
      safetyInstructions: safetyInstructions ?? this.safetyInstructions,
      status: status ?? this.status,
      maxVolunteers: maxVolunteers ?? this.maxVolunteers,
      minAge: minAge ?? this.minAge,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      coordinatorName: coordinatorName ?? this.coordinatorName,
      coordinatorPhone: coordinatorPhone ?? this.coordinatorPhone,
      participantIds: participantIds ?? this.participantIds,
      summaryNote: summaryNote ?? this.summaryNote,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
