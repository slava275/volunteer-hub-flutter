class ParticipantModel {
  const ParticipantModel({
    required this.id,
    required this.fullName,
    required this.phone,
    this.role = 'Волонтер',
    this.avatarUrl,
  });

  final String id;
  final String fullName;
  final String phone;
  final String role;
  final String? avatarUrl;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'В';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
