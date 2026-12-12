import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/task_model.dart';
import '../../../repositories/events_repository.dart';
import '../../../repositories/tasks_repository.dart';

// Події завдань
abstract class TasksEvent {}

class LoadTasks extends TasksEvent {
  LoadTasks({this.eventId});
  final String? eventId;
}

class FilterTasksPriorityChanged extends TasksEvent {
  FilterTasksPriorityChanged(this.priority);
  final TaskPriority? priority;
}

class CreateTaskSubmitted extends TasksEvent {
  CreateTaskSubmitted(this.task);
  final TaskModel task;
}

class UpdateTaskSubmitted extends TasksEvent {
  UpdateTaskSubmitted(this.task);
  final TaskModel task;
}

class UpdateTaskStatusSubmitted extends TasksEvent {
  UpdateTaskStatusSubmitted({required this.taskId, required this.status});
  final String taskId;
  final TaskStatus status;
}

class DeleteTaskSubmitted extends TasksEvent {
  DeleteTaskSubmitted(this.taskId);
  final String taskId;
}

// Стан завдань
class TasksState {
  const TasksState({
    this.tasks = const [],
    this.selectedEventId,
    this.priorityFilter,
    this.isLoading = false,
    this.errorMessage,
    this.actionMessage,
  });

  final List<TaskModel> tasks;
  final String? selectedEventId;
  final TaskPriority? priorityFilter;
  final bool isLoading;
  final String? errorMessage;
  final String? actionMessage;

  List<TaskModel> tasksForEvent(String? eventId) {
    return tasks.where((t) {
      final matchesEvent = eventId == null || t.eventId == eventId;
      final matchesPriority =
          priorityFilter == null || t.priority == priorityFilter;
      return matchesEvent && matchesPriority;
    }).toList();
  }

  List<TaskModel> get filteredTasks => tasksForEvent(selectedEventId);

  int countByStatus(TaskStatus status, {String? eventId}) {
    return tasks
        .where(
          (t) =>
              (eventId == null || t.eventId == eventId) && t.status == status,
        )
        .length;
  }

  double progressForEvent({String? eventId}) {
    final scoped =
        tasks.where((t) => eventId == null || t.eventId == eventId).toList();
    if (scoped.isEmpty) return 0;
    final doneCount = scoped.where((t) => t.status == TaskStatus.done).length;
    return doneCount / scoped.length;
  }

  TasksState copyWith({
    List<TaskModel>? tasks,
    String? selectedEventId,
    bool clearEventId = false,
    TaskPriority? priorityFilter,
    bool clearPriorityFilter = false,
    bool? isLoading,
    String? errorMessage,
    String? actionMessage,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      selectedEventId:
          clearEventId ? null : (selectedEventId ?? this.selectedEventId),
      priorityFilter:
          clearPriorityFilter ? null : (priorityFilter ?? this.priorityFilter),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      actionMessage: actionMessage,
    );
  }
}

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  TasksBloc(this._repository, this._eventsRepository)
    : super(const TasksState()) {
    on<LoadTasks>(_onLoad);
    on<FilterTasksPriorityChanged>(
      (event, emit) => emit(
        state.copyWith(
          priorityFilter: event.priority,
          clearPriorityFilter: event.priority == null,
        ),
      ),
    );
    on<CreateTaskSubmitted>(_onCreate);
    on<UpdateTaskSubmitted>(_onUpdate);
    on<UpdateTaskStatusSubmitted>(_onUpdateStatus);
    on<DeleteTaskSubmitted>(_onDelete);
  }

  final TasksRepository _repository;
  final EventsRepository _eventsRepository;

  Future<void> _onLoad(LoadTasks event, Emitter<TasksState> emit) async {
    emit(
      state.copyWith(
        isLoading: true,
        selectedEventId: event.eventId,
        clearEventId: event.eventId == null,
      ),
    );
    try {
      var tasks = await _repository.getTasks();
      if (tasks.isEmpty) {
        final events = await _eventsRepository.getEvents();
        if (events.isNotEmpty) {
          await _repository.seedInitialDataIfEmpty(events);
          tasks = await _repository.getTasks();
        }
      }
      emit(state.copyWith(isLoading: false, tasks: tasks));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onCreate(
    CreateTaskSubmitted event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _repository.createTask(event.task);
      final tasks = await _repository.getTasks();
      emit(
        state.copyWith(
          isLoading: false,
          tasks: tasks,
          actionMessage: 'Завдання створено у Cloud Firestore',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdate(
    UpdateTaskSubmitted event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _repository.updateTask(event.task);
      final tasks = await _repository.getTasks();
      emit(
        state.copyWith(
          isLoading: false,
          tasks: tasks,
          actionMessage: 'Завдання оновлено',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdateStatus(
    UpdateTaskStatusSubmitted event,
    Emitter<TasksState> emit,
  ) async {
    final index = state.tasks.indexWhere((t) => t.id == event.taskId);
    if (index == -1) return;
    try {
      final current = state.tasks[index];
      final updated = current.copyWith(
        status: event.status,
        completedAtLabel:
            event.status == TaskStatus.done ? 'Завершено щойно' : null,
      );
      await _repository.updateTask(updated);
      final tasks = await _repository.getTasks();
      emit(
        state.copyWith(
          tasks: tasks,
          actionMessage: 'Статус завдання оновлено',
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onDelete(
    DeleteTaskSubmitted event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _repository.deleteTask(event.taskId);
      final tasks = await _repository.getTasks();
      emit(
        state.copyWith(
          isLoading: false,
          tasks: tasks,
          actionMessage: 'Завдання видалено',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
