import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/event_model.dart';
import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../tasks/bloc/tasks_bloc.dart';
import 'bloc/events_bloc.dart';

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  int _selectedTab = 0; // 0 = Учасники, 1 = Завдання

  static String _formatDate(DateTime d) {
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
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  static String _formatTimeRange(DateTime start, DateTime end) {
    final s =
        '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
    final e =
        '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
    return '$s — $e (за Києвом)';
  }

  Future<void> _confirmDelete(BuildContext context, EventModel event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити захід?'),
        content: Text(
          'Ви впевнені, що хочете видалити захід «${event.title}»?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<EventsBloc>().add(DeleteEventSubmitted(event.id));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: RouteNames.events,
      child: BlocConsumer<EventsBloc, EventsState>(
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
        builder: (context, eventsState) {
          final event = eventsState.events
              .where((e) => e.id == widget.eventId)
              .firstOrNull;

          if (event == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Захід не знайдено'),
                  const SizedBox(height: 12),
                  TonalButton(
                    label: 'До переліку заходів',
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      RouteNames.events,
                    ),
                  ),
                ],
              ),
            );
          }

          final tasksCount = context
              .watch<TasksBloc>()
              .state
              .tasksForEvent(event.id)
              .length;
          final currentUserId =
              FirebaseAuth.instance.currentUser?.uid ?? 'u1';
          final isParticipant = event.participantIds.contains(currentUserId);
          final isOwner =
              event.createdBy == null || event.createdBy == currentUserId;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 860;
                final leftColumn = _buildLeftColumn(event);
                final rightColumn = _buildRightColumn(
                  context,
                  event,
                  tasksCount,
                  isParticipant,
                  isOwner,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBreadcrumb(context, event),
                    const SizedBox(height: 16),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 12, child: leftColumn),
                          const SizedBox(width: 24),
                          Expanded(flex: 7, child: rightColumn),
                        ],
                      )
                    else ...[
                      leftColumn,
                      const SizedBox(height: 20),
                      rightColumn,
                    ],
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildBreadcrumb(BuildContext context, EventModel event) {
    return InkWell(
      onTap: () => Navigator.pop(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.arrow_back, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'До переліку заходів / ${event.category} / ${event.title}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftColumn(EventModel event) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 260,
            width: double.infinity,
            color: AppColors.primary,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (event.coverImageUrl != null &&
                    event.coverImageUrl!.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: event.coverImageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    errorWidget: (_, _, _) => _bannerPlaceholder(),
                  )
                else
                  _bannerPlaceholder(),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC002B30)],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  bottom: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StatusChip(
                        label: 'ТЕРМІНОВА МІСІЯ',
                        background: AppColors.primary,
                        foreground: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.locationDetails.isNotEmpty
                            ? event.locationDetails
                            : event.location,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.verified_outlined,
                      size: 16, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    'Підтверджена ініціатива штабу допомоги',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                event.description,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              if (event.safetyInstructions.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.fieldFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.shield_outlined,
                              size: 18, color: AppColors.primary),
                          SizedBox(width: 8),
                          Text(
                            'Безпековий інструктаж та регламент чергування',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.safetyInstructions,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionCard(
          title: 'Місце збору та схема заїзду',
          icon: Icons.map_outlined,
          child: Container(
            height: 140,
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Icon(
                    Icons.location_on,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.pin_drop_outlined,
                          size: 16, color: AppColors.error),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          event.location,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _bannerPlaceholder() {
    return Container(
      color: AppColors.primary,
      child: const Center(
        child: Icon(
          Icons.volunteer_activism,
          size: 64,
          color: AppColors.tonal,
        ),
      ),
    );
  }

  Widget _buildRightColumn(
    BuildContext context,
    EventModel event,
    int tasksCount,
    bool isParticipant,
    bool isOwner,
  ) {
    final freeSlots =
        (event.maxVolunteers - event.participantsCount).clamp(0, event.maxVolunteers);

    return Column(
      children: [
        SectionCard(
          title: 'Параметри заходу',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ParamRow(
                icon: Icons.calendar_today_outlined,
                label: 'ДАТА ТА РОЗКЛАД',
                value: _formatDate(event.startDate),
                subValue: _formatTimeRange(event.startDate, event.endDate),
              ),
              const SizedBox(height: 16),
              _ParamRow(
                icon: Icons.location_on_outlined,
                label: 'ТОЧКА ДИСЛОКАЦІЇ',
                value: event.location,
                subValue: event.locationDetails,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.tonal,
                      child: Icon(Icons.person, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.coordinatorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            event.coordinatorPhone,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Заповнення квоти',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  Text(
                    '${event.participantsCount} / ${event.maxVolunteers} місць',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: event.quotaProgress,
                  minHeight: 6,
                  backgroundColor: AppColors.chipGrey,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Залишилося $freeSlots відкритих позицій',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Text(
                    'ДІЯ УЧАСНИКА',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Spacer(),
                  Text(
                    '• Вільна реєстрація',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: isParticipant
                    ? 'Скасувати участь'
                    : 'Приєднатися як учасник',
                icon: isParticipant
                    ? Icons.person_remove_outlined
                    : Icons.person_add_alt_1_outlined,
                onPressed: () {
                  final uid = FirebaseAuth.instance.currentUser?.uid ?? 'u1';
                  context.read<EventsBloc>().add(
                        ToggleEventParticipation(
                          eventId: event.id,
                          userId: uid,
                        ),
                      );
                },
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              const Text(
                'ПАНЕЛЬ КУРАТОРА ТА МОДЕРАЦІЇ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              if (isOwner) ...[
                PrimaryButton(
                  label: 'Додати завдання',
                  icon: Icons.add_task,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    RouteNames.taskCreateEdit,
                    arguments: {'eventId': event.id},
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TonalButton(
                        label: 'Редагувати',
                        icon: Icons.edit_outlined,
                        onPressed: () => Navigator.pushNamed(
                          context,
                          RouteNames.eventCreateEdit,
                          arguments: event,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          backgroundColor: AppColors.errorField,
                          side: BorderSide.none,
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _confirmDelete(context, event),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Видалити'),
                      ),
                    ),
                  ],
                ),
              ] else
                const Text(
                  'Додавати завдання, редагувати або видаляти захід може лише його автор.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _TabPill(
                      label: 'Учасники (${event.participantsCount})',
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TabPill(
                      label: 'Завдання ($tasksCount)',
                      selected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_selectedTab == 0)
                Text(
                  '${event.participantsCount} зареєстровано на захід',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                )
              else
                Text(
                  '$tasksCount активних завдань у межах заходу',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              const SizedBox(height: 12),
              TonalButton(
                label: _selectedTab == 0
                    ? 'Переглянути повний список учасників'
                    : 'Переглянути завдання заходу',
                icon: Icons.arrow_forward,
                onPressed: () {
                  if (_selectedTab == 0) {
                    Navigator.pushNamed(
                      context,
                      RouteNames.participantsList,
                      arguments: event.id,
                    );
                  } else {
                    Navigator.pushNamed(
                      context,
                      RouteNames.tasks,
                      arguments: event.id,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ParamRow extends StatelessWidget {
  const _ParamRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.subValue,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.fieldFill,
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (subValue.isNotEmpty)
                Text(
                  subValue,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.fieldFill,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
