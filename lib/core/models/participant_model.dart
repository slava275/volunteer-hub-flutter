import 'package:cloud_firestore/cloud_firestore.dart';

class ParticipantModel {
  const ParticipantModel({
    required this.id,
    required this.fullName,
    required this.phone,
    this.email = '',
    this.birthDate = '',
    this.role = 'Волонтер',
    this.avatarUrl,
  });

  final String id;
  final String fullName;
  final String phone;
  final String email;
  final String birthDate;
  final String role;
  final String? avatarUrl;

  factory ParticipantModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ParticipantModel.fromMap(doc.id, data);
  }

  factory ParticipantModel.fromMap(String id, Map<String, dynamic> map) {
    return ParticipantModel(
      id: id,
      fullName: (map['fullName'] as String?) ?? 'Волонтер',
      phone: (map['phone'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      birthDate: (map['birthDate'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'Волонтер',
      avatarUrl: map['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'birthDate': birthDate,
      'role': role,
      'avatarUrl': avatarUrl,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
  }

  ParticipantModel copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? email,
    String? birthDate,
    String? role,
    String? avatarUrl,
  }) {
    return ParticipantModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'В';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
