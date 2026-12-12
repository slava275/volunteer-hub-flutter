import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/models/event_model.dart';
import '../core/models/participant_model.dart';

abstract class EventsRepository {
  Stream<List<EventModel>> watchEvents();
  Future<List<EventModel>> getEvents();
  Future<EventModel?> getEventById(String id);
  Future<List<ParticipantModel>> getAllParticipants();
  Future<List<ParticipantModel>> getParticipantsForEvent(String eventId);
  Future<EventModel> createEvent(EventModel event);
  Future<EventModel> updateEvent(EventModel event);
  Future<void> deleteEvent(String eventId);
  Future<EventModel> toggleParticipation(String eventId, String userId);
  Future<void> seedInitialDataIfEmpty();
}

class FirestoreEventsRepository implements EventsRepository {
  FirestoreEventsRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _events =>
      _firestore.collection('events');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<List<EventModel>> watchEvents() {
    return _events
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(EventModel.fromFirestore).toList(),
        );
  }

  @override
  Future<List<EventModel>> getEvents() async {
    final snapshot = await _events.orderBy('updatedAt', descending: true).get();
    return snapshot.docs.map(EventModel.fromFirestore).toList();
  }

  @override
  Future<EventModel?> getEventById(String id) async {
    final doc = await _events.doc(id).get();
    if (!doc.exists) return null;
    return EventModel.fromFirestore(doc);
  }

  @override
  Future<List<ParticipantModel>> getAllParticipants() async {
    final snapshot = await _users.get();
    final list = snapshot.docs.map(ParticipantModel.fromFirestore).toList();
    list.sort((a, b) => a.fullName.compareTo(b.fullName));
    return list;
  }

  @override
  Future<List<ParticipantModel>> getParticipantsForEvent(String eventId) async {
    final event = await getEventById(eventId);
    if (event == null || event.participantIds.isEmpty) return [];
    final allUsers = await getAllParticipants();
    final ids = event.participantIds.toSet();
    return allUsers.where((u) => ids.contains(u.id)).toList();
  }

  @override
  Future<EventModel> createEvent(EventModel event) async {
    final user = _auth.currentUser;
    final uid = user?.uid;
    final now = DateTime.now();
    final participants = event.participantIds.isEmpty && uid != null
        ? [uid]
        : event.participantIds;

    var coordinatorName = event.coordinatorName;
    var coordinatorPhone = event.coordinatorPhone;

    if (uid != null) {
      final userDoc = await _users.doc(uid).get();
      final userData = userDoc.data();
      final profileName = (userData?['fullName'] as String?)?.trim();
      final profilePhone = (userData?['phone'] as String?)?.trim();

      if (profileName != null && profileName.isNotEmpty) {
        coordinatorName = profileName;
      } else if (user?.displayName != null &&
          user!.displayName!.trim().isNotEmpty) {
        coordinatorName = user.displayName!.trim();
      } else if (user?.email != null && user!.email!.isNotEmpty) {
        coordinatorName = user.email!.split('@').first;
      }

      if (profilePhone != null && profilePhone.isNotEmpty) {
        coordinatorPhone = profilePhone;
      }
    }

    final toSave = event.copyWith(
      createdBy: event.createdBy ?? uid,
      coordinatorName: coordinatorName,
      coordinatorPhone: coordinatorPhone,
      participantIds: participants,
      updatedAt: now,
    );

    final docRef = await _events.add(toSave.toMap());
    return toSave.copyWith(id: docRef.id);
  }

  @override
  Future<EventModel> updateEvent(EventModel event) async {
    final updated = event.copyWith(updatedAt: DateTime.now());
    await _events.doc(event.id).set(updated.toMap(), SetOptions(merge: true));
    return updated;
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    await _events.doc(eventId).delete();
  }

  @override
  Future<EventModel> toggleParticipation(String eventId, String userId) async {
    final docRef = _events.doc(eventId);
    final doc = await docRef.get();
    if (!doc.exists) throw 'Захід не знайдено';

    final current = EventModel.fromFirestore(doc);
    final ids = List<String>.from(current.participantIds);
    if (ids.contains(userId)) {
      ids.remove(userId);
    } else {
      if (ids.length >= current.maxVolunteers) {
        throw 'Усі місця на цей захід вже зайняті';
      }
      ids.add(userId);
    }

    final now = DateTime.now();
    await docRef.update({
      'participantIds': ids,
      'updatedAt': Timestamp.fromDate(now),
    });

    return current.copyWith(participantIds: ids, updatedAt: now);
  }

  @override
  Future<void> seedInitialDataIfEmpty() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final existing = await _events.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final coordinatorName =
        _auth.currentUser?.displayName?.isNotEmpty == true
            ? _auth.currentUser!.displayName!
            : 'Олена Ковальчук';

    final initialEvents = [
      EventModel(
        id: '',
        title: 'Логістика гуманітарної допомоги «Схід»',
        category: 'Гуманітарний напрямок',
        description:
            'Комплексна координація та розподіл критичного вантажу: медикаменти, мобільні системи фільтрації води та базові продуктові набори для громад Харківської та Сумської областей.',
        safetyInstructions:
            'Усі учасники зобовʼязані пройти 15-хвилинний вступний інструктаж цивільного захисту на пункті реєстрації. Обовʼязкова наявність закритого змінного взуття та посвідчення особи.',
        startDate: DateTime(2026, 12, 15, 10, 0),
        endDate: DateTime(2026, 12, 15, 18, 0),
        location: 'м. Київ, вул. Волонтерська, 12',
        locationDetails: 'Логістичний вузол «Дніпро-1»',
        status: EventStatus.active,
        maxVolunteers: 30,
        minAge: 18,
        coverImageUrl:
            'https://images.unsplash.com/photo-1593113598332-cd288d649433?auto=format&fit=crop&w=1000&q=80',
        coordinatorName: coordinatorName,
        participantIds: [uid],
        createdBy: uid,
        updatedAt: DateTime.now(),
      ),
      EventModel(
        id: '',
        title: 'Гуманітарний хаб: Сортування медикаментів',
        category: 'Гуманітарна логістика',
        description:
            'Прийом, перевірка термінів придатності та фасування аптечок першої лінії для мобільних бригад.',
        safetyInstructions:
            'Обовʼязкове використання нітрилових рукавичок та дотримання температурного режиму зберігання препаратів.',
        startDate: DateTime(2026, 12, 18, 10, 0),
        endDate: DateTime(2026, 12, 18, 17, 0),
        location: 'м. Київ, просп. Перемоги, 34',
        locationDetails: 'Сектор А-2 (Рампа)',
        status: EventStatus.active,
        maxVolunteers: 20,
        minAge: 18,
        coordinatorName: coordinatorName,
        participantIds: [uid],
        createdBy: uid,
        updatedAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      EventModel(
        id: '',
        title: 'Збір теплого одягу для переселенців',
        category: 'Соціальна підтримка',
        description:
            'Прийом, сортування за розмірами та підготовка до відправки зимового одягу та ковдр для родин ВПО.',
        safetyInstructions: 'Вхід на склад через центральний пункт охорони.',
        startDate: DateTime(2026, 12, 22, 9, 0),
        endDate: DateTime(2026, 12, 22, 15, 0),
        location: 'м. Львів, вул. Городоцька, 45',
        locationDetails: 'Центр підтримки №2',
        status: EventStatus.planned,
        maxVolunteers: 15,
        minAge: 16,
        coordinatorName: coordinatorName,
        participantIds: [uid],
        createdBy: uid,
        updatedAt: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
    ];

    final batch = _firestore.batch();
    for (final event in initialEvents) {
      final docRef = _events.doc();
      batch.set(docRef, event.toMap());
    }
    await batch.commit();
  }
}
