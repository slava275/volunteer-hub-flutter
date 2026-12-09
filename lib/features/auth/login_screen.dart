import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../events/bloc/events_bloc.dart';
import '../profile/bloc/profile_bloc.dart';
import '../tasks/bloc/tasks_bloc.dart';
import 'bloc/auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          LoginSubmitted(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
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
                    title: 'Вхід у систему',
                    subtitle: 'Увійдіть для доступу до заходів та завдань',
                  ),
                  const SizedBox(height: 24),
                  if (errorMessage != null) ...[
                    ErrorBanner(
                      title: 'Помилка автентифікації',
                      message: errorMessage,
                      onClose: () =>
                          context.read<AuthBloc>().add(AuthErrorCleared()),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) =>
                        (value == null || !value.contains('@'))
                            ? 'Введіть коректний email'
                            : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Пароль'),
                    obscureText: true,
                    validator: (value) => (value == null || value.isEmpty)
                        ? "Обов'язкове поле"
                        : null,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: isLoading ? 'Завантаження...' : 'Увійти',
                    onPressed: isLoading ? null : _submit,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pushNamed(
                          context, RouteNames.forgotPassword),
                      child: const Text(
                        'Забули пароль?',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AuthLinkRow(
                    filled: true,
                    text: 'Немає облікового запису?',
                    linkText: 'Зареєструватися',
                    onTap: () =>
                        Navigator.pushNamed(context, RouteNames.signUp),
                  ),
                  const SizedBox(height: 16),
                  const SecurityNote(text: 'Безпечна авторизація волонтерів'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
