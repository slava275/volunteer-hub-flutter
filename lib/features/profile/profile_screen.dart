import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../media/bloc/media_upload_bloc.dart';
import './bloc/profile_bloc.dart';
import './widgets/activity_card.dart';
import './widgets/avatar_card.dart';
import './widgets/password_requirements.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _passwordFormKey = GlobalKey<FormState>();
  static const _predefinedAvatars = [
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTrvBWmIiCcAQlb80ExmGotyPdWn7wGGDcoqb-VBMoWWQ&s=10',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRqaC1Uf3FngrWyCgf-vG0g3R0MA_71qq-tLaWfiw9YcQ&s=10',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTmEPrSVzghSjjw5qd4t6Y0klMm5TMBoyG9SHl78Z60qQ&s=10',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS-MV7nUlh7aMCvHyaxC278FZDvRzulNBK9yuvRZ8vcNg&s=10',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQgQWPEitOAuacniE-QGZSWk5C6-U2we82kvBJJgv-0eQ&s=10',
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  final TextEditingController _birthDateController = TextEditingController(
    text: '14.05.1992',
  );

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ProfileBloc>()..add(LoadProfile());
    final state = bloc.state;
    _nameController = TextEditingController(text: state.displayName);
    _phoneController = TextEditingController(text: state.phone);
    _emailController = TextEditingController(text: state.email);
    _birthDateController.text = state.birthDate;
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    final parts = value.split('.');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    final date = DateTime(year, month, day);
    if (date.day != day || date.month != month || date.year != year) {
      return null;
    }
    return date;
  }

  final TextEditingController _currentPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  final bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _birthDateController.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _cancel() {
    final state = context.read<ProfileBloc>().state;
    setState(() {
      _nameController.text = state.displayName;
      _phoneController.text = state.phone;
      _birthDateController.text = state.birthDate;
      _currentPassword.clear();
      _newPassword.clear();
      _confirmPassword.clear();
    });
  }

  Future<void> _pickBirthDate() async {
    final currentDate =
        _parseDate(_birthDateController.text) ?? DateTime(1992, 5, 14);
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _birthDateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
    context.read<MediaUploadBloc>().add(
      UploadImageRequested(
        bytes: bytes,
        folder: 'avatars/$uid',
        fileName: picked.name,
        targetKey: 'avatar',
      ),
    );
  }

  // Модальне вікно для завантаження фото у Supabase Storage або вибору URL
  void _openPhotoDialog() {
    final urlController = TextEditingController(
      text: context.read<ProfileBloc>().state.photoUrl ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, dialogSetState) => AlertDialog(
          title: const Text('Зміна фото профілю'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _pickAndUploadAvatar();
                  },
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: const Text('Завантажити файл у Supabase Storage'),
                ),
                const SizedBox(height: 20),
                const Text('Або оберіть готовий аватар:'),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final avatarUrl in _predefinedAvatars)
                      _buildAvatarOption(
                        avatarUrl,
                        selected: urlController.text == avatarUrl,
                        onTap: () {
                          urlController.text = avatarUrl;
                          dialogSetState(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Або введіть HTTPS-посилання:'),
                const SizedBox(height: 12),
                TextField(
                  controller: urlController,
                  onChanged: (_) => dialogSetState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'HTTPS посилання',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Скасувати'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newUrl = urlController.text.trim();
                Navigator.pop(dialogContext);
                if (newUrl.isNotEmpty) {
                  await _updatePhotoUrl(newUrl);
                }
              },
              child: const Text('Зберегти'),
            ),
          ],
        ),
      ),
    ).then((_) => urlController.dispose());
  }

  Widget _buildAvatarOption(
    String avatarUrl, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 3,
          ),
        ),
        child: ClipOval(
          child: Image.network(
            avatarUrl,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const CircleAvatar(radius: 28, child: Icon(Icons.person)),
          ),
        ),
      ),
    );
  }

  // Оновлення посилання на фото через ProfileBloc
  Future<void> _updatePhotoUrl(String url) async {
    context.read<ProfileBloc>().add(UpdateAvatarSubmitted(url));
  }

  Future<void> _save() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    final wantsNewPassword =
        _currentPassword.text.isNotEmpty ||
        _newPassword.text.isNotEmpty ||
        _confirmPassword.text.isNotEmpty;

    final bloc = context.read<ProfileBloc>();

    if (wantsNewPassword && _currentPassword.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введіть поточний пароль для підтвердження зміни.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    bloc.add(
      UpdateProfileSubmitted(
        displayName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        birthDate: _birthDateController.text.trim(),
      ),
    );

    if (wantsNewPassword) {
      bloc.add(
        ChangePasswordSubmitted(
          currentPassword: _currentPassword.text.trim(),
          newPassword: _newPassword.text.trim(),
        ),
      );
      _currentPassword.clear();
      _newPassword.clear();
      _confirmPassword.clear();
    }
  }

  bool _hasPasswordInput() =>
      _currentPassword.text.isNotEmpty ||
      _newPassword.text.isNotEmpty ||
      _confirmPassword.text.isNotEmpty;

  Widget _responsiveRow(List<Widget> children, {double breakpoint = 560}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= breakpoint;
        final spaced = <Widget>[];

        for (var i = 0; i < children.length; i++) {
          if (i > 0) {
            spaced.add(SizedBox(width: wide ? 16 : 0, height: wide ? 0 : 16));
          }
          spaced.add(wide ? Expanded(child: children[i]) : children[i]);
        }

        return wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: spaced,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: spaced,
              );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUploadingAvatar = context.select<MediaUploadBloc, bool>(
      (bloc) =>
          bloc.state is MediaUploadInProgress &&
          (bloc.state as MediaUploadInProgress).targetKey == 'avatar',
    );

    return BlocListener<MediaUploadBloc, MediaUploadState>(
      listener: (context, mediaState) {
        if (mediaState is MediaUploadSuccess &&
            mediaState.targetKey == 'avatar') {
          context.read<ProfileBloc>().add(
            UpdateAvatarSubmitted(mediaState.downloadUrl),
          );
          context.read<MediaUploadBloc>().add(ResetMediaUpload());
        } else if (mediaState is MediaUploadFailure &&
            mediaState.targetKey == 'avatar') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(mediaState.message),
              backgroundColor: AppColors.error,
            ),
          );
          context.read<MediaUploadBloc>().add(ResetMediaUpload());
        }
      },
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (!state.isLoading) {
            if (_nameController.text != state.displayName &&
                state.displayName.isNotEmpty) {
              _nameController.text = state.displayName;
            }
            if (_emailController.text != state.email &&
                state.email.isNotEmpty) {
              _emailController.text = state.email;
            }
            if (_phoneController.text != state.phone &&
                state.phone.isNotEmpty) {
              _phoneController.text = state.phone;
            }
            if (_birthDateController.text != state.birthDate &&
                state.birthDate.isNotEmpty) {
              _birthDateController.text = state.birthDate;
            }
          }
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.successMessage!)),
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
          final displayName =
              state.displayName.isNotEmpty ? state.displayName : 'Користувач';
          final initials = displayName.length >= 2
              ? displayName.substring(0, 2).toUpperCase()
              : 'ВЛ';
          final photoUrl = state.photoUrl;

          return AppShell(
            currentRoute: RouteNames.profile,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;

                  final left = Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          AvatarCard(
                            name: displayName,
                            initials: initials,
                            photoUrl: photoUrl,
                            onChangePhoto:
                                isUploadingAvatar ? null : _openPhotoDialog,
                          ),
                          if (isUploadingAvatar)
                            const Positioned.fill(
                              child: ColoredBox(
                                color: Color(0x66FFFFFF),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                            ),
                        ],
                      ),
                const SizedBox(height: 16),
                const ActivityCard(
                  hoursLabel: '142 год',
                  levelLabel: 'Рівень 4',
                  progress: 0.85,
                  description:
                      'Підтверджена участь у 28 штабних гуманітарних місіях.',
                ),
              ],
            );

            final right = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPersonalCard(),
                const SizedBox(height: 24),
                Form(
                  key: _passwordFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPasswordCard(),
                      const SizedBox(height: 24),
                      _buildActions(),
                    ],
                  ),
                ),
              ],
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 300, child: left),
                      const SizedBox(width: 24),
                      Expanded(child: right),
                    ],
                  )
                else ...[
                  left,
                  const SizedBox(height: 24),
                  right,
                ],
              ],
            );
          },
        ),
      ),
    );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 16,
      runSpacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Штаб волонтерів',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                Text(
                  'Профіль користувача',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              'Мій профіль',
              style: TextStyle(fontSize: 32, color: AppColors.textPrimary),
            ),
            SizedBox(height: 4),
            Text(
              'Керування особистими даними, верифікацією та безпекою облікового запису',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPersonalCard() {
    return SectionCard(
      title: 'Особисті дані',
      icon: Icons.badge_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: "Повне ім'я *",
            controller: _nameController,
            prefixIcon: Icons.person_outline,
            helperText: 'Відображається у звітах та відомостях чергувань',
          ),
          const SizedBox(height: 16),
          _responsiveRow([
            AppTextField(
              label: 'Контактний номер *',
              controller: _phoneController,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              helperText: 'Для оперативних дзвінків штабу',
            ),
            AppTextField(
              label: 'Email адреса (незмінний)',
              controller: _emailController,
              prefixIcon: Icons.mail_outline,
              suffixIcon: const Icon(
                Icons.verified_outlined,
                color: AppColors.primary,
              ),
              readOnly: true,
              helperText:
                  'Для зміни корпоративного email зверніться до техпідтримки',
            ),
          ]),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 420,
              child: AppTextField(
                label: 'Дата народження',
                controller: _birthDateController,
                prefixIcon: Icons.cake_outlined,
                readOnly: true,
                onTap: _pickBirthDate,
                suffixIcon: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _pickBirthDate,
                  icon: const Icon(
                    Icons.calendar_today_outlined,
                    color: AppColors.textSecondary,
                  ),
                ),
                keyboardType: TextInputType.datetime,
                helperText: 'Використовується для особистих даних профілю',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordCard() {
    return SectionCard(
      title: 'Зміна пароля',
      subtitle: 'Рекомендовано оновлювати щонайменше раз на 90 днів',
      icon: Icons.shield_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _responsiveRow([
            AppTextField(
              label: 'Поточний пароль',
              controller: _currentPassword,
              isPassword: true,
              validator: (value) =>
                  _hasPasswordInput() && (value == null || value.isEmpty)
                  ? "Введіть поточний пароль"
                  : null,
            ),
            AppTextField(
              label: 'Новий пароль',
              hint: 'Мінімум 8 символів',
              controller: _newPassword,
              isPassword: true,
              validator: (value) {
                final password = value ?? '';
                if (!_hasPasswordInput() || password.isNotEmpty) {
                  return _hasPasswordInput()
                      ? PasswordRequirements.validate(password)
                      : null;
                }
                return 'Введіть новий пароль';
              },
            ),
            AppTextField(
              label: 'Підтвердження',
              hint: 'Повторіть пароль',
              controller: _confirmPassword,
              isPassword: true,
              validator: (value) {
                final confirmation = value ?? '';
                if (!_hasPasswordInput()) return null;
                if (confirmation.isEmpty) return 'Підтвердіть новий пароль';
                if (confirmation != _newPassword.text) {
                  return 'Паролі не збігаються';
                }
                return null;
              },
            ),
          ], breakpoint: 640),
          const SizedBox(height: 16),
          const PasswordRequirements(),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.history, size: 18, color: AppColors.textSecondary),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Остання зміна облікового запису: щойно',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: _cancel,
              child: const Text(
                'Скасувати',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            PrimaryButton(
              label: _isLoading ? 'Збереження...' : 'Зберегти зміни',
              icon: Icons.save_outlined,
              expanded: false,
              onPressed: _isLoading ? null : _save,
            ),
          ],
        ),
      ],
    );
  }
}
