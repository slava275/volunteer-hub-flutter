import '../core/models/task_model.dart';

class TasksRepository {
  TasksRepository();

  final List<TaskModel> _tasks = [
    TaskModel(
      id: 'TSK-101',
      eventId: 'EV-8821',
      eventTitle: 'Логістика гуманітарної допомоги «Схід»',
      title: 'Розвантаження палет з медикаментами',
      description:
          'Прийняти вантажівку на рампі А-2, перевірити пломби та розмістити палети у зоні карантинного зберігання.',
      location: 'Сектор А-2 (Рампа)',
      priority: TaskPriority.high,
      status: TaskStatus.inProgress,
      deadline: DateTime(2025, 11, 15, 14, 30),
      assigneeId: 'u4',
      assigneeName: 'Максим Б.',
    ),
    TaskModel(
      id: 'TSK-102',
      eventId: 'EV-8821',
      eventTitle: 'Логістика гуманітарної допомоги «Схід»',
      title: 'Формування 200 індивідуальних наборів',
      description:
          'Перевірити комплектацію за списком №4 (турнікети, гемостатичні бинти, оклюзійні наліпки) та запакувати в бокси.',
      location: 'Стіл пакування №4',
      priority: TaskPriority.high,
      status: TaskStatus.todo,
      deadline: DateTime(2025, 11, 15, 16, 0),
      assigneeId: 'u1',
      assigneeName: 'Олена К.',
    ),
    TaskModel(
      id: 'TSK-103',
      eventId: 'EV-8821',
      eventTitle: 'Логістика гуманітарної допомоги «Схід»',
      title: 'Маркування ящиків за категоріями',
      description:
          'Нанести кольорові стікери та штрих-коди на сформовані коробки перед завантаженням у транспорт.',
      location: 'Головний ангар, ряд 3',
      priority: TaskPriority.medium,
      status: TaskStatus.inProgress,
      deadline: DateTime(2025, 11, 15, 17, 30),
      assigneeId: 'u3',
      assigneeName: 'Ірина Ш.',
    ),
    TaskModel(
      id: 'TSK-104',
      eventId: 'EV-8821',
      eventTitle: 'Логістика гуманітарної допомоги «Схід»',
      title: 'Внесення залишків у реєстр складу',
      description:
          'Звірити залишки на полицях із електронною відомістю та підтвердити звіт координатору.',
      location: 'Штабний термінал №1',
      priority: TaskPriority.low,
      status: TaskStatus.done,
      deadline: DateTime(2025, 11, 15, 12, 45),
      assigneeId: 'u6',
      assigneeName: 'Дмитро К.',
      completedAtLabel: 'Завершено 12:45',
    ),
    TaskModel(
      id: 'TSK-105',
      eventId: 'EV-8822',
      eventTitle: 'Гуманітарний хаб: Сортування медикаментів',
      title: 'Координація видачі гуманітарних наборів',
      description:
          'Організувати чергу та перевірити документи отримувачів згідно з відомістю.',
      location: 'Пункт видачі №1',
      priority: TaskPriority.high,
      status: TaskStatus.inProgress,
      deadline: DateTime(2025, 11, 15, 18, 0),
      assigneeId: 'u2',
      assigneeName: 'Андрій М.',
    ),
    TaskModel(
      id: 'TSK-106',
      eventId: 'EV-8823',
      eventTitle: 'Збір теплого одягу для переселенців',
      title: 'Складання списків волонтерів-водіїв',
      description:
          'Зібрати контакти водіїв з власним транспортом та узгодити маршрути доставки.',
      location: 'Координаційний офіс',
      priority: TaskPriority.medium,
      status: TaskStatus.todo,
      deadline: DateTime(2025, 11, 16, 12, 0),
      assigneeId: 'u5',
      assigneeName: 'Юлія Т.',
    ),
  ];

  Future<List<TaskModel>> getTasks({String? eventId}) async {
    await Future.delayed(const Duration(milliseconds: 160));
    if (eventId == null) return List.unmodifiable(_tasks);
    return _tasks.where((t) => t.eventId == eventId).toList();
  }

  Future<TaskModel> createTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 180));
    final created = task.copyWith(id: 'TSK-${100 + _tasks.length + 1}');
    _tasks.insert(0, created);
    return created;
  }

  Future<TaskModel> updateTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 160));
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
    return task;
  }

  Future<void> deleteTask(String taskId) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _tasks.removeWhere((t) => t.id == taskId);
  }
}
