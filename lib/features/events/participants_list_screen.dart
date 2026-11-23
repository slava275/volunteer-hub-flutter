import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import 'bloc/events_bloc.dart';

class ParticipantsListScreen extends StatefulWidget {
  const ParticipantsListScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<ParticipantsListScreen> createState() => _ParticipantsListScreenState();
}

class _ParticipantsListScreenState extends State<ParticipantsListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: RouteNames.events,
      showHqStatus: true,
      child: BlocBuilder<EventsBloc, EventsState>(
        builder: (context, state) {
          final event =
              state.events.where((e) => e.id == widget.eventId).firstOrNull;
          final allParticipants = event == null
              ? state.participants
              : state.participantsForEvent(event);

          final q = _query.trim().toLowerCase();
          final filtered = q.isEmpty
              ? allParticipants
              : allParticipants
                  .where(
                    (p) =>
                        p.fullName.toLowerCase().contains(q) ||
                        p.phone.toLowerCase().contains(q),
                  )
                  .toList();

          return Padding(
            padding: const EdgeInsets.all(24),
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
                      Flexible(
                        child: Text(
                          'Заходи > ${event?.title ?? 'Захід'} > Учасники',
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
                Row(
                  children: [
                    const Text(
                      'Список учасників заходу',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    StatusChip(
                      label: '${allParticipants.length} волонтери',
                      background: AppColors.chipGrey,
                      foreground: AppColors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Пошук за імʼям або номером телефону...',
                    prefixIcon:
                        const Icon(Icons.search, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14004F58),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'Учасників не знайдено',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const Divider(
                              height: 1,
                              color: AppColors.fieldFill,
                            ),
                            itemBuilder: (context, index) {
                              final p = filtered[index];
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 4,
                                ),
                                title: Text(
                                  p.fullName,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                ),
                                trailing: Text(
                                  p.phone,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondaryOf(context),
                                  ),
                                ),
                              );
                            },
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
