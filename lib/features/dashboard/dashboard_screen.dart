import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/event_model.dart' as core_event;
import '../../core/models/task_model.dart' as core_task;
import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../events/bloc/events_bloc.dart';
import '../tasks/bloc/tasks_bloc.dart';
import 'models/event_item.dart';
import 'models/task_item.dart';
import 'widgets/event_card.dart';
import 'widgets/section_title.dart';
import 'widgets/task_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static TaskItem _mapTask(core_task.TaskModel t) {
    final priority = switch (t.priority) {
      core_task.TaskPriority.high => TaskPriority.high,
      core_task.TaskPriority.medium => TaskPriority.medium,
      core_task.TaskPriority.low => TaskPriority.low,
    };
    final status = switch (t.status) {
      core_task.TaskStatus.todo => TaskStatus.todo,
      core_task.TaskStatus.inProgress => TaskStatus.inProgress,
      core_task.TaskStatus.done => TaskStatus.done,
    };
    final hh = t.deadline.hour.toString().padLeft(2, '0');
    final mm = t.deadline.minute.toString().padLeft(2, '0');
    return TaskItem(
      project: t.eventTitle,
      title: t.title,
      priority: priority,
      status: status,
      dueLabel: '${t.deadline.day}.${t.deadline.month}, $hh:$mm',
      isUrgent: t.priority == core_task.TaskPriority.high &&
          t.status != core_task.TaskStatus.done,
    );
  }

  static EventItem _mapEvent(core_event.EventModel e) {
    final status = e.status == core_event.EventStatus.active
        ? EventStatus.active
        : EventStatus.planned;
    final start =
        '${e.startDate.hour.toString().padLeft(2, '0')}:${e.startDate.minute.toString().padLeft(2, '0')}';
    final end =
        '${e.endDate.hour.toString().padLeft(2, '0')}:${e.endDate.minute.toString().padLeft(2, '0')}';
    return EventItem(
      title: e.title,
      status: status,
      participantsLabel: '${e.participantsCount} учасників',
      dateLabel: '${e.startDate.day}.${e.startDate.month}, $start - $end',
      location: e.location,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state.tasks.take(3).toList();
    final events = context
        .watch<EventsBloc>()
        .state
        .events
        .where((e) =>
            e.status == core_event.EventStatus.active ||
            e.status == core_event.EventStatus.planned)
        .take(3)
        .toList();

    return AppShell(
      currentRoute: RouteNames.dashboard,
      showHqStatus: true,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, RouteNames.eventCreateEdit),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Створити захід',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns = constraints.maxWidth >= 800;

            final tasksSection = _buildTasks(context, tasks);
            final eventsSection = _buildEvents(context, events);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 24),
                if (twoColumns)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 10, child: tasksSection),
                      const SizedBox(width: 24),
                      Expanded(flex: 7, child: eventsSection),
                    ],
                  )
                else ...[
                  tasksSection,
                  const SizedBox(height: 24),
                  eventsSection,
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ШТАБ ОПЕРАТИВНОГО РЕАГУВАННЯ',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Головна панель',
                style: TextStyle(fontSize: 36, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        TonalButton(
          label: 'Фільтр',
          icon: Icons.tune,
          onPressed: () =>
              Navigator.pushReplacementNamed(context, RouteNames.events),
        ),
      ],
    );
  }

  Widget _buildTasks(
      BuildContext context, List<core_task.TaskModel> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Мої призначені завдання',
          count: tasks.length,
          actionLabel: 'Усі завдання',
          actionIcon: Icons.arrow_forward,
          onAction: () =>
              Navigator.pushReplacementNamed(context, RouteNames.tasks),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tasks.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) =>
              TaskCard(task: _mapTask(tasks[index])),
        ),
      ],
    );
  }

  Widget _buildEvents(
      BuildContext context, List<core_event.EventModel> events) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Найближчі заходи',
          count: events.length,
          actionLabel: 'Усі заходи',
          actionIcon: Icons.calendar_month_outlined,
          onAction: () =>
              Navigator.pushReplacementNamed(context, RouteNames.events),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: events.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final event = events[index];
            return EventCard(
              event: _mapEvent(event),
              onDetails: () => Navigator.pushNamed(
                context,
                RouteNames.eventDetails,
                arguments: event.id,
              ),
            );
          },
        ),
      ],
    );
  }
}
