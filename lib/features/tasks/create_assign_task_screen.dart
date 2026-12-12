import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/participant_model.dart';
import '../../core/models/task_model.dart';
import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../events/bloc/events_bloc.dart';
import 'bloc/tasks_bloc.dart';

class CreateAssignTaskScreen extends StatefulWidget {
  const CreateAssignTaskScreen({
    super.key,
    this.eventId,
    this.existingTask,
  });

  final String? eventId;
  final TaskModel? existingTask;

  @override
  State<CreateAssignTaskScreen> createState() => _CreateAssignTaskScreenState();
}

class _CreateAssignTaskScreenState extends State<CreateAssignTaskScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  late TaskPriority _priority;
  late DateTime _deadline;
  String? _selectedEventId;
  String? _selectedAssigneeId;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _locationController = TextEditingController(text: t?.location ?? '');
    _priority = t?.priority ?? TaskPriority.high;
    _deadline = t?.deadline ?? DateTime.now().add(const Duration(hours: 6));
    _selectedEventId = t?.eventId ?? widget.eventId;
    _selectedAssigneeId = t?.assigneeId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  static String _formatDeadline(DateTime d) {
    const months = [
      'січня',
      'лютого',
      'березня',
      'квітня',
      'травня',
      'червня',
      'липня',
      'серпня',
      'вересня',
      'жовтня',
      'листопада',
      'грудня',
    ];
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hh:$mm';
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (time == null) return;
    setState(() {
      _deadline =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _save(List<ParticipantModel> participants, String eventTitle) {
    if (!_formKey.currentState!.validate()) return;
    final assignee =
        participants.where((p) => p.id == _selectedAssigneeId).firstOrNull;
    final task = TaskModel(
      id: widget.existingTask?.id ?? '',
      eventId: _selectedEventId ?? '',
      eventTitle: eventTitle,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      priority: _priority,
      status: widget.existingTask?.status ?? TaskStatus.todo,
      deadline: _deadline,
      assigneeId: assignee?.id,
      assigneeName: assignee?.fullName,
      createdBy:
          widget.existingTask?.createdBy ??
          FirebaseAuth.instance.currentUser?.uid,
    );

    final bloc = context.read<TasksBloc>();
    if (_isEditing) {
      bloc.add(UpdateTaskSubmitted(task));
    } else {
      bloc.add(CreateTaskSubmitted(task));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final eventsState = context.watch<EventsBloc>().state;
    final events = eventsState.events
        .where(
          (e) =>
              e.createdBy == null ||
              e.createdBy == currentUid ||
              (_isEditing && e.id == widget.existingTask?.eventId),
        )
        .toList();
    final participants = eventsState.participants;

    if (events.isEmpty) {
      _selectedEventId = null;
    } else if (_selectedEventId == null ||
        !events.any((e) => e.id == _selectedEventId)) {
      _selectedEventId = events.first.id;
    }

    if (participants.isEmpty) {
      _selectedAssigneeId = null;
    } else if (_selectedAssigneeId == null ||
        !participants.any((p) => p.id == _selectedAssigneeId)) {
      _selectedAssigneeId = participants.first.id;
    }

    final selectedEventTitle = events
            .where((e) => e.id == _selectedEventId)
            .firstOrNull
            ?.title ??
        'Волонтерський захід';

    return AppShell(
      currentRoute: RouteNames.tasks,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_back,
                          size: 16, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        _isEditing
                            ? 'Завдання > Редагування завдання'
                            : 'Завдання > Створення нового завдання',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Створити / Призначити завдання',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Заповніть інформацію для волонтера в межах заходу.',
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                SectionCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          label: 'Назва завдання *',
                          controller: _titleController,
                          hintText: 'Сортування медичних аптечок першої лінії',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Введіть назву завдання'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Опис завдання *',
                          controller: _descriptionController,
                          maxLines: 4,
                          hintText: 'Містить інструкції та вимоги до виконання',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Введіть опис завдання'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        if (events.isNotEmpty) ...[
                          const Text(
                            'Захід *',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedEventId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.fieldFill,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            items: events
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.id,
                                    child: Text(
                                      e.title,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedEventId = v),
                          ),
                          const SizedBox(height: 16),
                        ],
                        const Text(
                          'Пріоритет *',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.fieldFill,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              _PriorityOption(
                                label: 'Низький',
                                dotColor: AppColors.textMuted,
                                selected: _priority == TaskPriority.low,
                                onTap: () =>
                                    setState(() => _priority = TaskPriority.low),
                              ),
                              _PriorityOption(
                                label: 'Середній',
                                dotColor: AppColors.warning,
                                selected: _priority == TaskPriority.medium,
                                onTap: () => setState(
                                    () => _priority = TaskPriority.medium),
                              ),
                              _PriorityOption(
                                label: 'Високий',
                                dotColor: AppColors.error,
                                selected: _priority == TaskPriority.high,
                                onTap: () => setState(
                                    () => _priority = TaskPriority.high),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Виконавець *',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedAssigneeId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.fieldFill,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: participants
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p.id,
                                  child: Text('${p.fullName} (${p.phone})'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedAssigneeId = v),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Кінцевий термін (Дедлайн) *',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _pickDeadline,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.fieldFill,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatDeadline(_deadline),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Локація / Місце виконання *',
                          controller: _locationController,
                          prefixIcon: Icons.location_on_outlined,
                          hintText: 'Склад №2 (вул. Волонтерська, 14)',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Вкажіть місце виконання'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Скасувати'),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 160,
                              child: PrimaryButton(
                                label: 'Зберегти',
                                icon: Icons.check,
                                onPressed: () =>
                                    _save(participants, selectedEventTitle),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriorityOption extends StatelessWidget {
  const _PriorityOption({
    required this.label,
    required this.dotColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color dotColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
