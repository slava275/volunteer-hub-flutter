import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../events/bloc/events_bloc.dart';
import '../profile/bloc/profile_bloc.dart';
import '../profile/widgets/password_requirements.dart';
import '../tasks/bloc/tasks_bloc.dart';
import 'bloc/auth_bloc.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? "Обов'язкове поле" : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    final fullName = '${_firstName.text.trim()} ${_lastName.text.trim()}';
    context.read<AuthBloc>().add(
          SignUpSubmitted(
            email: email,
            password: _password.text,
            fullName: fullName,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      maxWidth: 440,
      child: AuthCard(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              context.read<ProfileBloc>().add(LoadProfile());
              context.read<EventsBloc>().add(LoadEvents());
              context.read<TasksBloc>().add(LoadTasks());
              Navigator.pushReplacementNamed(context, RouteNames.dashboard);
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            final errorMessage = state is AuthError ? state.message : null;

            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(
                    overline: 'VOLUNTEERHUB',
                    title: 'Реєстрація',
                    subtitle: 'Створіть обліковий запис волонтера в системі',
                    icon: Icons.favorite,
                    iconBackground: AppColors.tonal,
                    iconColor: AppColors.primary,
                  ),
                  const SizedBox(height: 24),
                  if (errorMessage != null) ...[
                    ErrorBanner(
                      title: 'Помилка реєстрації',
                      message: errorMessage,
                      onClose: () =>
                          context.read<AuthBloc>().add(AuthErrorCleared()),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: "Ім'я",
                          controller: _firstName,
                          validator: (value) => _required(value),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          label: 'Прізвище',
                          controller: _lastName,
                          validator: (value) => _required(value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Контактний номер',
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    validator: (value) => _required(value),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Електронна пошта (Email)',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) return "Обов'язкове поле";
                      if (!email.contains('@') || !email.contains('.')) {
                        return 'Введіть коректний email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Пароль',
                    controller: _password,
                    isPassword: true,
                    validator: (value) =>
                        PasswordRequirements.validate(value ?? ''),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Підтвердження пароля',
                    controller: _confirm,
                    isPassword: true,
                    validator: (value) =>
                        value != _password.text ? 'Паролі не збігаються' : null,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: isLoading ? 'Завантаження...' : 'Зареєструватися',
                    onPressed: isLoading ? null : _submit,
                  ),
                  const SizedBox(height: 16),
                  AuthLinkRow(
                    text: 'Вже маєте акаунт?',
                    linkText: 'Увійти',
                    onTap: () => Navigator.pushReplacementNamed(
                        context, RouteNames.login),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
