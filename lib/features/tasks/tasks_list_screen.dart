import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/task_model.dart';
import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../events/bloc/events_bloc.dart';
import 'bloc/tasks_bloc.dart';

class TasksListScreen extends StatelessWidget {
  const TasksListScreen({super.key, this.eventId});

  final String? eventId;

  static String _formatDeadline(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return 'До $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final allEvents = context.watch<EventsBloc>().state.events;
    final currentEvent = eventId == null
        ? null
        : allEvents.where((e) => e.id == eventId).firstOrNull;
    final eventTitle = currentEvent?.title;
    final canCreateTask = eventId != null
        ? (currentEvent != null &&
            (currentEvent.createdBy == null ||
                currentEvent.createdBy == currentUid))
        : allEvents.any(
            (e) => e.createdBy == null || e.createdBy == currentUid,
          );

    return AppShell(
      currentRoute: RouteNames.tasks,
      child: BlocConsumer<TasksBloc, TasksState>(
        listener: (context, state) {
          if (state.actionMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.actionMessage!)),
            );
          }
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final tasks = state.tasksForEvent(eventId);
          final totalForScope = state.tasks
              .where((t) => eventId == null || t.eventId == eventId)
              .length;
          final todoCount =
              state.countByStatus(TaskStatus.todo, eventId: eventId);
          final inProgressCount =
              state.countByStatus(TaskStatus.inProgress, eventId: eventId);
          final doneCount =
              state.countByStatus(TaskStatus.done, eventId: eventId);
          final progress = state.progressForEvent(eventId: eventId);
          final progressPercent = (progress * 100).round();

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eventTitle != null) ...[
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.arrow_back,
                            size: 16, color: AppColors.textMuted),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Заходи > $eventTitle > Завдання заходу',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          eventId == null ? 'Усі завдання' : 'Завдання заходу',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        StatusChip(
                          label: '$totalForScope завдань',
                          background: AppColors.tonal,
                          foreground: AppColors.primary,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _PriorityDropdown(
                          value: state.priorityFilter,
                          onChanged: (val) => context
                              .read<TasksBloc>()
                              .add(FilterTasksPriorityChanged(val)),
                        ),
                        if (canCreateTask) ...[
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 190,
                            child: PrimaryButton(
                              label: 'Створити завдання',
                              icon: Icons.add,
                              onPressed: () => Navigator.pushNamed(
                                context,
                                RouteNames.taskCreateEdit,
                                arguments: {'eventId': eventId},
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 760;
                    final cards = [
                      _KpiCard(
                        title: 'Прогрес виконання',
                        value: '$progressPercent%',
                        subtitle: 'виконано',
                        progress: progress,
                        icon: Icons.pie_chart_outline,
                      ),
                      _KpiCard(
                        title: 'До виконання',
                        value: '$todoCount',
                        subtitle: 'у черзі • Потребують призначення',
                        icon: Icons.circle,
                        iconColor: AppColors.textMuted,
                      ),
                      _KpiCard(
                        title: 'В процесі',
                        value: '$inProgressCount',
                        subtitle: 'активні • Виконуються зараз',
                        icon: Icons.circle,
                        iconColor: AppColors.primaryLight,
                      ),
                      _KpiCard(
                        title: 'Завершено',
                        value: '$doneCount',
                        subtitle: 'закрито • Звіти завантажено',
                        icon: Icons.check_circle_outline,
                        iconColor: AppColors.successText,
                      ),
                    ];
                    if (wide) {
                      return Row(
                        children: [
                          for (var i = 0; i < cards.length; i++) ...[
                            Expanded(child: cards[i]),
                            if (i < cards.length - 1) const SizedBox(width: 16),
                          ],
                        ],
                      );
                    }
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.9,
                      children: cards,
                    );
                  },
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: tasks.isEmpty
                      ? const Center(
                          child: Text(
                            'Завдань за обраним фільтром немає',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        )
                      : ListView.separated(
                          itemCount: tasks.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) => _TaskRowCard(
                            task: tasks[index],
                            deadlineLabel: _formatDeadline(tasks[index].deadline),
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PriorityDropdown extends StatelessWidget {
  const _PriorityDropdown({required this.value, required this.onChanged});

  final TaskPriority? value;
  final ValueChanged<TaskPriority?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.chipGrey),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskPriority?>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          items: const [
            DropdownMenuItem(value: null, child: Text('Всі пріоритети')),
            DropdownMenuItem(value: TaskPriority.high, child: Text('Високий')),
            DropdownMenuItem(
                value: TaskPriority.medium, child: Text('Середній')),
            DropdownMenuItem(value: TaskPriority.low, child: Text('Низький')),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    this.iconColor = AppColors.primary,
    this.progress,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Icon(icon, size: 14, color: iconColor),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: AppColors.chipGrey,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TaskRowCard extends StatelessWidget {
  const _TaskRowCard({required this.task, required this.deadlineLabel});

  final TaskModel task;
  final String deadlineLabel;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TasksBloc>();

    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: task.priority == TaskPriority.high
                ? AppColors.errorContainer
                : AppColors.fieldFill,
            child: Icon(
              task.status == TaskStatus.done
                  ? Icons.assignment_turned_in_outlined
                  : task.priority == TaskPriority.high
                      ? Icons.priority_high
                      : Icons.inventory_2_outlined,
              size: 18,
              color: task.priority == TaskPriority.high
                  ? AppColors.error
                  : AppColors.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  children: [
                    Text(
                      task.location,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      task.completedAtLabel ?? deadlineLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: task.status == TaskStatus.done
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _priorityChip(task.priority),
          const SizedBox(width: 8),
          if (task.assigneeName != null) ...[
            StatusChip(
              label: task.assigneeName!,
              background: AppColors.fieldFill,
              foreground: AppColors.textPrimary,
              icon: Icons.person_outline,
            ),
            const SizedBox(width: 8),
          ],
          _statusChip(task.status),
          PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'todo') {
                bloc.add(UpdateTaskStatusSubmitted(
                    taskId: task.id, status: TaskStatus.todo));
              } else if (action == 'inProgress') {
                bloc.add(UpdateTaskStatusSubmitted(
                    taskId: task.id, status: TaskStatus.inProgress));
              } else if (action == 'done') {
                bloc.add(UpdateTaskStatusSubmitted(
                    taskId: task.id, status: TaskStatus.done));
              } else if (action == 'edit') {
                Navigator.pushNamed(
                  context,
                  RouteNames.taskCreateEdit,
                  arguments: {'task': task},
                );
              } else if (action == 'delete') {
                bloc.add(DeleteTaskSubmitted(task.id));
              }
            },
            itemBuilder: (_) {
              final currentUid = FirebaseAuth.instance.currentUser?.uid;
              final isOwner =
                  task.createdBy == null || task.createdBy == currentUid;
              return [
                const PopupMenuItem(
                  value: 'todo',
                  child: Text('Статус: До виконання'),
                ),
                const PopupMenuItem(
                  value: 'inProgress',
                  child: Text('Статус: В процесі'),
                ),
                const PopupMenuItem(
                  value: 'done',
                  child: Text('Статус: Виконано'),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'edit', child: Text('Редагувати')),
                if (isOwner)
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Видалити',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
              ];
            },
          ),
        ],
      ),
    );
  }

  StatusChip _priorityChip(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return const StatusChip(
          label: 'Високий',
          background: AppColors.errorContainer,
          foreground: AppColors.error,
          dotColor: AppColors.error,
        );
      case TaskPriority.medium:
        return const StatusChip(
          label: 'Середній',
          background: AppColors.fieldFill,
          foreground: AppColors.warning,
          dotColor: AppColors.warning,
        );
      case TaskPriority.low:
        return const StatusChip(
          label: 'Низький',
          background: AppColors.chipGrey,
          foreground: AppColors.textSecondary,
          dotColor: AppColors.textMuted,
        );
    }
  }

  StatusChip _statusChip(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo:
        return const StatusChip(
          label: 'До виконання',
          background: AppColors.chipGrey,
          foreground: AppColors.textSecondary,
          dotColor: AppColors.textMuted,
        );
      case TaskStatus.inProgress:
        return const StatusChip(
          label: 'В процесі',
          background: AppColors.chipCyan,
          foreground: AppColors.primary,
          dotColor: AppColors.primary,
        );
      case TaskStatus.done:
        return const StatusChip(
          label: 'Виконано',
          background: AppColors.success,
          foreground: AppColors.successText,
          icon: Icons.check,
        );
    }
  }
}
