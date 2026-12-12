import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/models/participant_model.dart';

abstract class UsersRepository {
  Future<ParticipantModel?> getUserProfile(String uid);
  Future<List<ParticipantModel>> getAllUsers();
  Stream<List<ParticipantModel>> watchAllUsers();
  Future<void> saveUserProfile(ParticipantModel user);
  Future<void> updateAvatarUrl(String uid, String avatarUrl);
  Future<ParticipantModel> ensureUserProfile({
    required String uid,
    required String email,
    String? fullName,
    String? phone,
    String? birthDate,
    String? avatarUrl,
  });
}

class FirestoreUsersRepository implements UsersRepository {
  FirestoreUsersRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Future<ParticipantModel?> getUserProfile(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return ParticipantModel.fromFirestore(doc);
  }

  @override
  Future<List<ParticipantModel>> getAllUsers() async {
    final snapshot = await _users.orderBy('fullName').get();
    return snapshot.docs.map(ParticipantModel.fromFirestore).toList();
  }

  @override
  Stream<List<ParticipantModel>> watchAllUsers() {
    return _users.orderBy('fullName').snapshots().map(
      (snapshot) => snapshot.docs.map(ParticipantModel.fromFirestore).toList(),
    );
  }

  @override
  Future<void> saveUserProfile(ParticipantModel user) async {
    await _users.doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }

  @override
  Future<void> updateAvatarUrl(String uid, String avatarUrl) async {
    await _users.doc(uid).set(
      {
        'avatarUrl': avatarUrl,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<ParticipantModel> ensureUserProfile({
    required String uid,
    required String email,
    String? fullName,
    String? phone,
    String? birthDate,
    String? avatarUrl,
  }) async {
    final existing = await getUserProfile(uid);
    if (existing != null) {
      return existing;
    }

    final created = ParticipantModel(
      id: uid,
      fullName: (fullName != null && fullName.trim().isNotEmpty)
          ? fullName.trim()
          : (email.isNotEmpty ? email.split('@').first : 'Волонтер'),
      phone: phone ?? '+380 50 123 4567',
      email: email,
      birthDate: birthDate ?? '14.05.1992',
      role: 'Координатор',
      avatarUrl: avatarUrl,
    );
    await saveUserProfile(created);
    return created;
  }
}
