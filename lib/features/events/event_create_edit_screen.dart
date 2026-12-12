import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/models/event_model.dart';
import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../media/bloc/media_upload_bloc.dart';
import '../profile/bloc/profile_bloc.dart';
import 'bloc/events_bloc.dart';

class EventCreateEditScreen extends StatefulWidget {
  const EventCreateEditScreen({super.key, this.existingEvent});

  final EventModel? existingEvent;

  @override
  State<EventCreateEditScreen> createState() => _EventCreateEditScreenState();
}

class _EventCreateEditScreenState extends State<EventCreateEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _volunteersController;
  late final TextEditingController _minAgeController;
  late final TextEditingController _locationController;
  late final TextEditingController _coverUrlController;

  late DateTime _startDate;
  late DateTime _endDate;
  late EventStatus _status;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEvent;
    _titleController = TextEditingController(text: e?.title ?? '');
    _categoryController =
        TextEditingController(text: e?.category ?? 'Гуманітарна логістика');
    _descriptionController = TextEditingController(text: e?.description ?? '');
    _volunteersController =
        TextEditingController(text: (e?.maxVolunteers ?? 30).toString());
    _minAgeController =
        TextEditingController(text: (e?.minAge ?? 18).toString());
    _locationController = TextEditingController(text: e?.location ?? '');
    _coverUrlController =
        TextEditingController(text: e?.coverImageUrl ?? '');
    _startDate = e?.startDate ?? DateTime.now().add(const Duration(days: 1));
    _endDate = e?.endDate ??
        DateTime.now().add(const Duration(days: 1, hours: 6));
    _status = e?.status ?? EventStatus.planned;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _volunteersController.dispose();
    _minAgeController.dispose();
    _locationController.dispose();
    _coverUrlController.dispose();
    super.dispose();
  }

  static String _formatDateTime(DateTime dt) {
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    final combined =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isStart) {
        _startDate = combined;
      } else {
        _endDate = combined;
      }
    });
  }

  Future<void> _pickAndUploadCover() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    context.read<MediaUploadBloc>().add(
      UploadImageRequested(
        bytes: bytes,
        folder: 'events',
        fileName: picked.name,
        targetKey: 'event_cover',
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final maxVolunteers = int.tryParse(_volunteersController.text.trim()) ?? 20;
    final minAge = int.tryParse(_minAgeController.text.trim()) ?? 18;
    final cover = _coverUrlController.text.trim();
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;
    final profileState = context.read<ProfileBloc>().state;
    final currentUserName = profileState.displayName.trim().isNotEmpty
        ? profileState.displayName.trim()
        : (user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : (user?.email?.split('@').first ?? 'Волонтер'));
    final currentUserPhone = profileState.phone.trim().isNotEmpty
        ? profileState.phone.trim()
        : '+38 (044) 234-56-78';

    final model = EventModel(
      id: widget.existingEvent?.id ?? '',
      title: _titleController.text.trim(),
      category: _categoryController.text.trim(),
      description: _descriptionController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      location: _locationController.text.trim(),
      locationDetails: widget.existingEvent?.locationDetails ?? '',
      safetyInstructions: widget.existingEvent?.safetyInstructions ??
          'Обовʼязковий вступний інструктаж перед початком зміни.',
      status: _status,
      maxVolunteers: maxVolunteers,
      minAge: minAge,
      coverImageUrl: cover.isEmpty ? null : cover,
      coordinatorName:
          widget.existingEvent?.coordinatorName ?? currentUserName,
      coordinatorPhone:
          widget.existingEvent?.coordinatorPhone ?? currentUserPhone,
      participantIds:
          widget.existingEvent?.participantIds ?? [?uid],
      createdBy: widget.existingEvent?.createdBy ?? uid,
    );

    final bloc = context.read<EventsBloc>();
    if (_isEditing) {
      bloc.add(UpdateEventSubmitted(model));
    } else {
      bloc.add(CreateEventSubmitted(model));
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final existing = widget.existingEvent;
    if (existing == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити захід?'),
        content: Text('Видалити «${existing.title}» без можливості відновлення?'),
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
    if (confirmed == true && mounted) {
      context.read<EventsBloc>().add(DeleteEventSubmitted(existing.id));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: RouteNames.events,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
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
                            ? 'Заходи / Редагування #${widget.existingEvent!.id}'
                            : 'Заходи / Створення нового заходу',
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
                  'Створення / Редагування заходу',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Введіть параметри волонтерського заходу та скоординуйте графік команди',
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
                          label: 'Назва заходу *',
                          controller: _titleController,
                          hintText: 'Наприклад: Логістика гуманітарної допомоги «Схід»',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Введіть назву заходу'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, c) {
                            final wide = c.maxWidth >= 560;
                            final categoryField = AppTextField(
                              label: 'Категорія *',
                              controller: _categoryController,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? "Обов'язкове поле"
                                  : null,
                            );
                            final statusField = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Статус заходу',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<EventStatus>(
                                  initialValue: _status,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: AppColors.fieldFill,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: EventStatus.planned,
                                      child: Text('Заплановано'),
                                    ),
                                    DropdownMenuItem(
                                      value: EventStatus.active,
                                      child: Text('Активний'),
                                    ),
                                    DropdownMenuItem(
                                      value: EventStatus.completed,
                                      child: Text('Завершено'),
                                    ),
                                    DropdownMenuItem(
                                      value: EventStatus.cancelled,
                                      child: Text('Скасовано'),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _status = val);
                                    }
                                  },
                                ),
                              ],
                            );
                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: categoryField),
                                  const SizedBox(width: 16),
                                  Expanded(child: statusField),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                categoryField,
                                const SizedBox(height: 16),
                                statusField,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Опис заходу *',
                          controller: _descriptionController,
                          maxLines: 4,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Введіть опис заходу'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _DatePickerTile(
                                label: 'Дата та час початку *',
                                value: _formatDateTime(_startDate),
                                onTap: () => _pickDateTime(isStart: true),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _DatePickerTile(
                                label: 'Дата та час завершення *',
                                value: _formatDateTime(_endDate),
                                onTap: () => _pickDateTime(isStart: false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'Потрібна кількість волонтерів *',
                                controller: _volunteersController,
                                keyboardType: TextInputType.number,
                                prefixIcon: Icons.group_outlined,
                                validator: (v) {
                                  final n = int.tryParse(v ?? '');
                                  if (n == null || n <= 0) {
                                    return 'Вкажіть число > 0';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: AppTextField(
                                label: 'Мінімальний вік волонтерів',
                                controller: _minAgeController,
                                keyboardType: TextInputType.number,
                                prefixIcon: Icons.badge_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Локація / Адреса *',
                          controller: _locationController,
                          prefixIcon: Icons.location_on_outlined,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Вкажіть адресу проведення'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        BlocConsumer<MediaUploadBloc, MediaUploadState>(
                          listener: (context, mediaState) {
                            if (mediaState is MediaUploadSuccess &&
                                mediaState.targetKey == 'event_cover') {
                              setState(() {
                                _coverUrlController.text =
                                    mediaState.downloadUrl;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Обкладинку завантажено у Supabase Storage',
                                  ),
                                ),
                              );
                              context.read<MediaUploadBloc>().add(
                                ResetMediaUpload(),
                              );
                            } else if (mediaState is MediaUploadFailure &&
                                mediaState.targetKey == 'event_cover') {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(mediaState.message),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              context.read<MediaUploadBloc>().add(
                                ResetMediaUpload(),
                              );
                            }
                          },
                          builder: (context, mediaState) {
                            final uploading =
                                mediaState is MediaUploadInProgress &&
                                mediaState.targetKey == 'event_cover';
                            final coverUrl = _coverUrlController.text.trim();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (coverUrl.isNotEmpty) ...[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: CachedNetworkImage(
                                      imageUrl: coverUrl,
                                      height: 160,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholder: (_, _) => const SizedBox(
                                        height: 160,
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                      errorWidget: (_, _, _) => Container(
                                        height: 100,
                                        color: AppColors.fieldFill,
                                        alignment: Alignment.center,
                                        child: const Text(
                                          'Не вдалося завантажити превʼю зображення',
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: AppTextField(
                                        label: 'Посилання на обкладинку (URL)',
                                        controller: _coverUrlController,
                                        prefixIcon: Icons.image_outlined,
                                        hintText: 'https://...',
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    SizedBox(
                                      height: 52,
                                      child: TonalButton(
                                        label: uploading
                                            ? 'Завантаження...'
                                            : 'Завантажити файл',
                                        icon: Icons.cloud_upload_outlined,
                                        onPressed: uploading
                                            ? null
                                            : _pickAndUploadCover,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            if (_isEditing)
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                ),
                                onPressed: _delete,
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Видалити захід'),
                              ),
                            const Spacer(),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Скасувати'),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 160,
                              child: PrimaryButton(
                                label: 'Зберегти',
                                icon: Icons.save_outlined,
                                onPressed: _save,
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

class _DatePickerTile extends StatelessWidget {
  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
