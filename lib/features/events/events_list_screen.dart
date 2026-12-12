import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/event_model.dart';
import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import 'bloc/events_bloc.dart';

class EventsListScreen extends StatelessWidget {
  const EventsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: RouteNames.events,
      showHqStatus: true,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, RouteNames.eventCreateEdit),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Новий захід',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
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
        builder: (context, state) {
          final filtered = state.filteredEvents;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, filtered.length, state.events.length),
                      const SizedBox(height: 20),
                      _buildSearchAndFilters(context, state),
                    ],
                  ),
                ),
              ),
              if (state.isLoading && state.events.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (filtered.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'Заходів за вашим запитом не знайдено',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount =
                          constraints.crossAxisExtent >= 820 ? 2 : 1;
                      return SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final event = filtered[index];
                            return _EventListCard(event: event);
                          },
                          childCount: filtered.length,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          mainAxisExtent: 286,
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int shown, int total) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'КООРДИНАЦІЙНИЙ МОДУЛЬ • РЕЄСТР МІСІЙ',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Заходи',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ],
          ),
        ),
        Text(
          'Відображено: $shown з $total позицій',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(BuildContext context, EventsState state) {
    final bloc = context.read<EventsBloc>();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sideMenuOf(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: (value) => bloc.add(SearchEventsChanged(value)),
            decoration: InputDecoration(
              hintText: 'Пошук за назвою або локацією...',
              prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surfaceOf(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterPill(
                label: 'Всі',
                selected: state.statusFilter == null,
                onTap: () => bloc.add(FilterEventsStatusChanged(null)),
              ),
              _FilterPill(
                label: 'Активний',
                selected: state.statusFilter == EventStatus.active,
                onTap: () =>
                    bloc.add(FilterEventsStatusChanged(EventStatus.active)),
              ),
              _FilterPill(
                label: 'Заплановано',
                selected: state.statusFilter == EventStatus.planned,
                onTap: () =>
                    bloc.add(FilterEventsStatusChanged(EventStatus.planned)),
              ),
              _FilterPill(
                label: 'Завершено',
                selected: state.statusFilter == EventStatus.completed,
                onTap: () =>
                    bloc.add(FilterEventsStatusChanged(EventStatus.completed)),
              ),
              _FilterPill(
                label: 'Скасовано',
                selected: state.statusFilter == EventStatus.cancelled,
                onTap: () =>
                    bloc.add(FilterEventsStatusChanged(EventStatus.cancelled)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
      color: selected ? AppColors.primary : AppColors.chipGrey,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _EventListCard extends StatelessWidget {
  const _EventListCard({required this.event});

  final EventModel event;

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
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}, $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final statusBadge = _statusChip(event.status);
    final isCancelled = event.status == EventStatus.cancelled;
    final isCompleted = event.status == EventStatus.completed;

    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  event.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              statusBadge,
            ],
          ),
          const SizedBox(height: 8),
          Text(
            event.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: isCancelled
                    ? AppColors.error
                    : AppColors.textSecondaryOf(context),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatDate(event.startDate),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 15,
                color: isCancelled
                    ? AppColors.error
                    : AppColors.textSecondaryOf(context),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  event.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isCancelled && event.summaryNote != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.errorField,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                event.summaryNote!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.error),
              ),
            )
          else if (isCompleted && event.summaryNote != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Text(
                    'Підсумок місії:',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  const Spacer(),
                  Text(
                    event.summaryNote!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                const Text(
                  'Набір волонтерів',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const Spacer(),
                Text(
                  '${event.participantsCount} / ${event.maxVolunteers} осіб',
                  style: const TextStyle(
                    fontSize: 12,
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
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              if (!isCompleted && !isCancelled)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.fieldFill,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '+${event.participantsCount} учасн.',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                )
              else
                Text(
                  isCompleted ? 'Звіт здано' : 'Призупинено',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: event.status == EventStatus.active
                      ? AppColors.primary
                      : AppColors.fieldFill,
                  foregroundColor: event.status == EventStatus.active
                      ? Colors.white
                      : AppColors.textPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () => Navigator.pushNamed(
                  context,
                  RouteNames.eventDetails,
                  arguments: event.id,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(isCompleted ? 'Звіт' : 'Деталі'),
                    const SizedBox(width: 6),
                    Icon(
                      isCompleted
                          ? Icons.description_outlined
                          : Icons.arrow_forward,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  StatusChip _statusChip(EventStatus status) {
    switch (status) {
      case EventStatus.active:
        return const StatusChip(
          label: 'Активний',
          background: AppColors.chipCyan,
          foreground: AppColors.primary,
          dotColor: AppColors.primary,
        );
      case EventStatus.planned:
        return const StatusChip(
          label: 'Заплановано',
          background: AppColors.fieldFill,
          foreground: AppColors.primary,
          dotColor: AppColors.primaryLight,
        );
      case EventStatus.completed:
        return const StatusChip(
          label: 'Завершено',
          background: AppColors.chipGrey,
          foreground: AppColors.textSecondary,
          icon: Icons.check,
        );
      case EventStatus.cancelled:
        return const StatusChip(
          label: 'Скасовано',
          background: AppColors.errorContainer,
          foreground: AppColors.error,
          dotColor: AppColors.error,
        );
    }
  }
}
