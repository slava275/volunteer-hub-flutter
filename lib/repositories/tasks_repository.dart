import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/models/event_model.dart';
import '../core/models/task_model.dart';

abstract class TasksRepository {
  Stream<List<TaskModel>> watchTasks({String? eventId});
  Future<List<TaskModel>> getTasks({String? eventId});
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(String taskId);
  Future<void> seedInitialDataIfEmpty(List<EventModel> events);
}

class FirestoreTasksRepository implements TasksRepository {
  FirestoreTasksRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');

  @override
  Stream<List<TaskModel>> watchTasks({String? eventId}) {
    final uid = _auth.currentUser?.uid;
    Query<Map<String, dynamic>> query = _tasks.orderBy(
      'updatedAt',
      descending: true,
    );
    if (eventId != null) {
      query = _tasks.where('eventId', isEqualTo: eventId);
    }
    return query.snapshots().map((snapshot) {
      final all = snapshot.docs.map(TaskModel.fromFirestore).toList();
      if (uid == null) return all;
      return all
          .where((t) => t.assigneeId == uid || t.createdBy == uid)
          .toList();
    });
  }

  @override
  Future<List<TaskModel>> getTasks({String? eventId}) async {
    final uid = _auth.currentUser?.uid;
    Query<Map<String, dynamic>> query = _tasks.orderBy(
      'updatedAt',
      descending: true,
    );
    if (eventId != null) {
      query = _tasks.where('eventId', isEqualTo: eventId);
    }
    final snapshot = await query.get();
    final all = snapshot.docs.map(TaskModel.fromFirestore).toList();
    if (uid == null) return all;
    return all
        .where((t) => t.assigneeId == uid || t.createdBy == uid)
        .toList();
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    final uid = _auth.currentUser?.uid;
    final toSave = task.copyWith(
      createdBy: task.createdBy ?? uid,
      updatedAt: DateTime.now(),
    );
    final docRef = await _tasks.add(toSave.toMap());
    return toSave.copyWith(id: docRef.id);
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    final updated = task.copyWith(updatedAt: DateTime.now());
    await _tasks.doc(task.id).set(updated.toMap(), SetOptions(merge: true));
    return updated;
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _tasks.doc(taskId).delete();
  }

  @override
  Future<void> seedInitialDataIfEmpty(List<EventModel> events) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || events.isEmpty) return;

    final existing = await _tasks.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final primaryEvent = events.first;
    final secondEvent = events.length > 1 ? events[1] : primaryEvent;
    final assigneeName =
        _auth.currentUser?.displayName?.isNotEmpty == true
            ? _auth.currentUser!.displayName!
            : 'Волонтер';

    final initialTasks = [
      TaskModel(
        id: '',
        eventId: primaryEvent.id,
        eventTitle: primaryEvent.title,
        title: 'Розвантаження палет з медикаментами',
        description:
            'Прийняти вантажівку на рампі А-2, перевірити пломби та розмістити палети у зоні карантинного зберігання.',
        location: 'Сектор А-2 (Рампа)',
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        deadline: DateTime(2026, 12, 15, 14, 30),
        assigneeId: uid,
        assigneeName: assigneeName,
        createdBy: uid,
        updatedAt: DateTime.now(),
      ),
      TaskModel(
        id: '',
        eventId: primaryEvent.id,
        eventTitle: primaryEvent.title,
        title: 'Формування 200 індивідуальних наборів',
        description:
            'Перевірити комплектацію за списком №4 (турнікети, гемостатичні бинти, оклюзійні наліпки) та запакувати в бокси.',
        location: 'Стіл пакування №4',
        priority: TaskPriority.high,
        status: TaskStatus.todo,
        deadline: DateTime(2026, 12, 15, 16, 0),
        assigneeId: uid,
        assigneeName: assigneeName,
        createdBy: uid,
        updatedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      TaskModel(
        id: '',
        eventId: secondEvent.id,
        eventTitle: secondEvent.title,
        title: 'Внесення залишків у реєстр складу',
        description:
            'Звірити залишки на полицях із електронною відомістю та підтвердити звіт координатору.',
        location: 'Штабний термінал №1',
        priority: TaskPriority.low,
        status: TaskStatus.done,
        deadline: DateTime(2026, 12, 18, 12, 45),
        assigneeId: uid,
        assigneeName: assigneeName,
        completedAtLabel: 'Завершено 12:45',
        createdBy: uid,
        updatedAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
    ];

    final batch = _firestore.batch();
    for (final task in initialTasks) {
      final docRef = _tasks.doc();
      batch.set(docRef, task.toMap());
    }
    await batch.commit();
  }
}
