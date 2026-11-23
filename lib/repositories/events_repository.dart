import '../core/models/event_model.dart';
import '../core/models/participant_model.dart';

class EventsRepository {
  EventsRepository();

  final List<ParticipantModel> _participants = [
    const ParticipantModel(id: 'u1', fullName: 'Олена Ковальчук', phone: '+380 50 123 4567', role: 'Координатор'),
    const ParticipantModel(id: 'u2', fullName: 'Андрій Мельник', phone: '+380 67 987 6543'),
    const ParticipantModel(id: 'u3', fullName: 'Ірина Шевченко', phone: '+380 93 456 7890'),
    const ParticipantModel(id: 'u4', fullName: 'Максим Бондаренко', phone: '+380 66 321 0987'),
    const ParticipantModel(id: 'u5', fullName: 'Юлія Ткач', phone: '+380 97 654 3210'),
    const ParticipantModel(id: 'u6', fullName: 'Дмитро Кравченко', phone: '+380 50 888 7766'),
    const ParticipantModel(id: 'u7', fullName: 'Оксана Василенко', phone: '+380 68 234 1122'),
    const ParticipantModel(id: 'u8', fullName: 'Сергій Поліщук', phone: '+380 63 555 4321'),
    const ParticipantModel(id: 'u9', fullName: 'Тетяна Мороз', phone: '+380 95 111 8900'),
    const ParticipantModel(id: 'u10', fullName: 'Василь Лисенко', phone: '+380 67 444 3322'),
    const ParticipantModel(id: 'u11', fullName: 'Марина Павленко', phone: '+380 50 678 9012'),
    const ParticipantModel(id: 'u12', fullName: 'Роман Савченко', phone: '+380 93 789 0123'),
    const ParticipantModel(id: 'u13', fullName: 'Наталія Руденко', phone: '+380 66 890 1234'),
    const ParticipantModel(id: 'u14', fullName: 'Олександр Сидоренко', phone: '+380 98 901 2345'),
    const ParticipantModel(id: 'u15', fullName: 'Вікторія Кузьменко', phone: '+380 50 012 3456'),
    const ParticipantModel(id: 'u16', fullName: 'Богдан Федоренко', phone: '+380 67 123 4560'),
    const ParticipantModel(id: 'u17', fullName: 'Аліна Гриценко', phone: '+380 93 234 5671'),
    const ParticipantModel(id: 'u18', fullName: 'Тарас Марченко', phone: '+380 66 345 6782'),
    const ParticipantModel(id: 'u19', fullName: 'Світлана Іванова', phone: '+380 97 456 7893'),
    const ParticipantModel(id: 'u20', fullName: 'Євген Костенко', phone: '+380 50 567 8904'),
    const ParticipantModel(id: 'u21', fullName: 'Ольга Романенко', phone: '+380 68 678 9015'),
    const ParticipantModel(id: 'u22', fullName: 'Павло Литвин', phone: '+380 63 789 0126'),
    const ParticipantModel(id: 'u23', fullName: 'Анна Семенюк', phone: '+380 95 890 1237'),
    const ParticipantModel(id: 'u24', fullName: 'Артем Гончарук', phone: '+380 67 901 2348'),
  ];

  final List<EventModel> _events = [
    EventModel(
      id: 'EV-8821',
      title: 'Логістика гуманітарної допомоги «Схід»',
      category: 'Гуманітарний напрямок',
      description:
          'Комплексна координація та розподіл критичного вантажу: медикаменти, мобільні системи фільтрації води та базові продуктові набори для громад Харківської та Сумської областей. Ми обʼєднуємо зусилля міських автопідприємств, цивільних волонтерів та технічних спеціалістів.',
      safetyInstructions:
          'Усі учасники зобовʼязані пройти 15-хвилинний вступний інструктаж цивільного захисту на пункті реєстрації. Обовʼязкова наявність закритого змінного взуття з твердою підошвою та посвідчення особи. Захисні рукавички та сигнальні жилети надаються штабом при вході.',
      startDate: DateTime(2025, 11, 15, 10, 0),
      endDate: DateTime(2025, 11, 15, 18, 0),
      location: 'м. Київ, вул. Волонтерська, 12',
      locationDetails: 'Логістичний вузол «Дніпро-1»',
      status: EventStatus.active,
      maxVolunteers: 30,
      minAge: 18,
      coverImageUrl:
          'https://images.unsplash.com/photo-1593113598332-cd288d649433?auto=format&fit=crop&w=1000&q=80',
      participantIds: List.generate(24, (i) => 'u${i + 1}'),
      updatedAt: DateTime(2025, 11, 14, 9, 41),
    ),
    EventModel(
      id: 'EV-8822',
      title: 'Гуманітарний хаб: Сортування медикаментів',
      category: 'Гуманітарна логістика',
      description:
          'Прийом, перевірка термінів придатності та фасування аптечок першої лінії для мобільних бригад.',
      safetyInstructions:
          'Обовʼязкове використання нітрилових рукавичок та дотримання температурного режиму зберігання препаратів.',
      startDate: DateTime(2025, 11, 15, 10, 0),
      endDate: DateTime(2025, 11, 15, 17, 0),
      location: 'м. Київ, просп. Перемоги, 34',
      locationDetails: 'Сектор А-2 (Рампа)',
      status: EventStatus.active,
      maxVolunteers: 20,
      minAge: 18,
      participantIds: List.generate(18, (i) => 'u${i + 1}'),
      updatedAt: DateTime(2025, 11, 14, 11, 20),
    ),
    EventModel(
      id: 'EV-8823',
      title: 'Збір теплого одягу для переселенців',
      category: 'Соціальна підтримка',
      description:
          'Прийом, сортування за розмірами та підготовка до відправки зимового одягу та ковдр для родин ВПО.',
      safetyInstructions: 'Вхід на склад через центральний пункт охорони.',
      startDate: DateTime(2025, 11, 20, 9, 0),
      endDate: DateTime(2025, 11, 20, 15, 0),
      location: 'м. Дніпро, вул. Січових Стрільців, 8',
      locationDetails: 'Центр підтримки №2',
      status: EventStatus.planned,
      maxVolunteers: 15,
      minAge: 16,
      participantIds: List.generate(6, (i) => 'u${i + 1}'),
      updatedAt: DateTime(2025, 11, 12, 16, 0),
    ),
    EventModel(
      id: 'EV-8824',
      title: 'Відновлення пошкоджених осель',
      category: 'Відбудова інфраструктури',
      description:
          'Допомога у розчищенні дворів, заміні віконних конструкцій та герметизації покрівель у громаді.',
      safetyInstructions: 'Обовʼязково мати будівельні рукавички та захисні окуляри.',
      startDate: DateTime(2025, 11, 2, 8, 30),
      endDate: DateTime(2025, 11, 2, 17, 30),
      location: 'с. Макарів, Київська обл.',
      locationDetails: 'Виїзна бригада №4',
      status: EventStatus.completed,
      maxVolunteers: 32,
      minAge: 18,
      participantIds: List.generate(24, (i) => 'u${i + 1}'),
      summaryNote: '32 волонтери • 4 оселі відремонтовано',
      updatedAt: DateTime(2025, 11, 3, 10, 0),
    ),
    EventModel(
      id: 'EV-8825',
      title: 'Донорський день у волонтерському центрі',
      category: 'Охорона здоровʼя',
      description: 'Організація виїзної станції переливання крові та супровід донорів.',
      safetyInstructions: 'Стандартні вимоги до донорів крові.',
      startDate: DateTime(2025, 10, 28, 11, 0),
      endDate: DateTime(2025, 10, 28, 16, 0),
      location: 'м. Одеса, вул. Канатна, 15',
      locationDetails: 'Волонтерський центр',
      status: EventStatus.cancelled,
      maxVolunteers: 20,
      minAge: 18,
      participantIds: const ['u1', 'u2', 'u3'],
      summaryNote:
          'Перенесено на запит обласного банку крові через позапланову дезінфекцію приміщень.',
      updatedAt: DateTime(2025, 10, 27, 18, 15),
    ),
    EventModel(
      id: 'EV-8826',
      title: 'Фасування продуктових наборів',
      category: 'Гуманітарна логістика',
      description:
          'Формування базових продовольчих пакетів тривалого зберігання для прифронтових громад.',
      safetyInstructions: 'Наявність санітарної книжки або довідки вітається.',
      startDate: DateTime(2025, 11, 16, 9, 0),
      endDate: DateTime(2025, 11, 16, 15, 0),
      location: 'м. Львів, Центр підтримки',
      locationDetails: 'Зал №1',
      status: EventStatus.planned,
      maxVolunteers: 20,
      minAge: 16,
      participantIds: List.generate(12, (i) => 'u${i + 1}'),
      updatedAt: DateTime(2025, 11, 13, 14, 0),
    ),
  ];

  Future<List<EventModel>> getEvents() async {
    await Future.delayed(const Duration(milliseconds: 180));
    return List.unmodifiable(_events);
  }

  Future<EventModel?> getEventById(String id) async {
    await Future.delayed(const Duration(milliseconds: 80));
    for (final e in _events) {
      if (e.id == id) return e;
    }
    return null;
  }

  Future<List<ParticipantModel>> getAllParticipants() async {
    await Future.delayed(const Duration(milliseconds: 80));
    return List.unmodifiable(_participants);
  }

  Future<List<ParticipantModel>> getParticipantsForEvent(String eventId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final event = _events.where((e) => e.id == eventId).firstOrNull;
    if (event == null) return [];
    final ids = event.participantIds.toSet();
    return _participants.where((p) => ids.contains(p.id)).toList();
  }

  Future<EventModel> createEvent(EventModel event) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final created = event.copyWith(
      id: 'EV-${1000 + _events.length + 1}',
      updatedAt: DateTime.now(),
    );
    _events.insert(0, created);
    return created;
  }

  Future<EventModel> updateEvent(EventModel event) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _events.indexWhere((e) => e.id == event.id);
    final updated = event.copyWith(updatedAt: DateTime.now());
    if (index != -1) {
      _events[index] = updated;
    }
    return updated;
  }

  Future<void> deleteEvent(String eventId) async {
    await Future.delayed(const Duration(milliseconds: 180));
    _events.removeWhere((e) => e.id == eventId);
  }

  Future<EventModel> toggleParticipation(String eventId, String userId) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index == -1) throw 'Захід не знайдено';

    final current = _events[index];
    final ids = List<String>.from(current.participantIds);
    if (ids.contains(userId)) {
      ids.remove(userId);
    } else {
      if (ids.length >= current.maxVolunteers) {
        throw 'Усі місця на цей захід вже зайняті';
      }
      ids.add(userId);
    }
    final updated = current.copyWith(
      participantIds: ids,
      updatedAt: DateTime.now(),
    );
    _events[index] = updated;
    return updated;
  }
}
