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
  final DateTime? updatedAt;

  int get participantsCount => participantIds.length;

  double get quotaProgress =>
      maxVolunteers <= 0 ? 0 : (participantsCount / maxVolunteers).clamp(0.0, 1.0);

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
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
