import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/event_model.dart';
import '../../../core/models/participant_model.dart';
import '../../../repositories/events_repository.dart';

// Події заходів
abstract class EventsEvent {}

class LoadEvents extends EventsEvent {}

class SearchEventsChanged extends EventsEvent {
  SearchEventsChanged(this.query);
  final String query;
}

class FilterEventsStatusChanged extends EventsEvent {
  FilterEventsStatusChanged(this.status);
  final EventStatus? status;
}

class CreateEventSubmitted extends EventsEvent {
  CreateEventSubmitted(this.event);
  final EventModel event;
}

class UpdateEventSubmitted extends EventsEvent {
  UpdateEventSubmitted(this.event);
  final EventModel event;
}

class DeleteEventSubmitted extends EventsEvent {
  DeleteEventSubmitted(this.eventId);
  final String eventId;
}

class ToggleEventParticipation extends EventsEvent {
  ToggleEventParticipation({required this.eventId, required this.userId});
  final String eventId;
  final String userId;
}

// Стан заходів
class EventsState {
  const EventsState({
    this.events = const [],
    this.participants = const [],
    this.searchQuery = '',
    this.statusFilter,
    this.isLoading = false,
    this.errorMessage,
    this.actionMessage,
  });

  final List<EventModel> events;
  final List<ParticipantModel> participants;
  final String searchQuery;
  final EventStatus? statusFilter;
  final bool isLoading;
  final String? errorMessage;
  final String? actionMessage;

  List<EventModel> get filteredEvents {
    final q = searchQuery.trim().toLowerCase();
    return events.where((e) {
      final matchesStatus = statusFilter == null || e.status == statusFilter;
      final matchesQuery =
          q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.location.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  List<ParticipantModel> participantsForEvent(EventModel event) {
    final ids = event.participantIds.toSet();
    return participants.where((p) => ids.contains(p.id)).toList();
  }

  EventsState copyWith({
    List<EventModel>? events,
    List<ParticipantModel>? participants,
    String? searchQuery,
    EventStatus? statusFilter,
    bool clearStatusFilter = false,
    bool? isLoading,
    String? errorMessage,
    String? actionMessage,
  }) {
    return EventsState(
      events: events ?? this.events,
      participants: participants ?? this.participants,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      actionMessage: actionMessage,
    );
  }
}

class EventsBloc extends Bloc<EventsEvent, EventsState> {
  EventsBloc(this._repository) : super(const EventsState()) {
    on<LoadEvents>(_onLoad);
    on<SearchEventsChanged>(
      (event, emit) => emit(state.copyWith(searchQuery: event.query)),
    );
    on<FilterEventsStatusChanged>(
      (event, emit) => emit(
        state.copyWith(
          statusFilter: event.status,
          clearStatusFilter: event.status == null,
        ),
      ),
    );
    on<CreateEventSubmitted>(_onCreate);
    on<UpdateEventSubmitted>(_onUpdate);
    on<DeleteEventSubmitted>(_onDelete);
    on<ToggleEventParticipation>(_onToggleParticipation);
  }

  final EventsRepository _repository;

  Future<void> _onLoad(LoadEvents event, Emitter<EventsState> emit) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _repository.seedInitialDataIfEmpty();
      final events = await _repository.getEvents();
      final participants = await _repository.getAllParticipants();
      emit(
        state.copyWith(
          isLoading: false,
          events: events,
          participants: participants,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onCreate(
    CreateEventSubmitted event,
    Emitter<EventsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _repository.createEvent(event.event);
      final events = await _repository.getEvents();
      final participants = await _repository.getAllParticipants();
      emit(
        state.copyWith(
          isLoading: false,
          events: events,
          participants: participants,
          actionMessage: 'Захід успішно створено у Cloud Firestore',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdate(
    UpdateEventSubmitted event,
    Emitter<EventsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _repository.updateEvent(event.event);
      final events = await _repository.getEvents();
      emit(
        state.copyWith(
          isLoading: false,
          events: events,
          actionMessage: 'Зміни заходу збережено',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onDelete(
    DeleteEventSubmitted event,
    Emitter<EventsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _repository.deleteEvent(event.eventId);
      final events = await _repository.getEvents();
      emit(
        state.copyWith(
          isLoading: false,
          events: events,
          actionMessage: 'Захід видалено',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onToggleParticipation(
    ToggleEventParticipation event,
    Emitter<EventsState> emit,
  ) async {
    try {
      final updated = await _repository.toggleParticipation(
        event.eventId,
        event.userId,
      );
      final events = await _repository.getEvents();
      final participants = await _repository.getAllParticipants();
      final joined = updated.participantIds.contains(event.userId);
      emit(
        state.copyWith(
          events: events,
          participants: participants,
          actionMessage: joined
              ? 'Ви приєдналися до заходу як учасник'
              : 'Ви скасували участь у заході',
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }
}
