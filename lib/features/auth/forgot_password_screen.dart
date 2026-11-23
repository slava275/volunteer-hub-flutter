import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routes/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import 'bloc/auth_bloc.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _send() {
    final email = _emailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _emailError = 'Введіть коректний email');
      return;
    }
    setState(() => _emailError = null);
    context.read<AuthBloc>().add(PasswordResetRequested(email: email));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Column(
        children: [
          const AuthHeader(
            overline: 'ПЛАТФОРМА ДІЙ',
            overlineAccent: 'VolunteerHub',
            title: 'Відновлення пароля',
            subtitle:
                'Введіть зареєстровану електронну пошту для отримання посилання на скидання пароля',
            iconBackground: AppColors.tonal,
            iconColor: AppColors.primary,
          ),
          const SizedBox(height: 24),
          AuthCard(
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                final isLoading = state is AuthLoading;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state is AuthPasswordResetSent)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          'Посилання для скидання пароля надіслано на ${state.email}',
                          style: const TextStyle(color: AppColors.successText),
                        ),
                      ),
                    if (state is AuthError)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          state.message,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                    AppTextField(
                      label: 'Електронна пошта',
                      controller: _emailController,
                      prefixIcon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      errorText: _emailError,
                      helperText:
                          'Система надішле захищений одноразовий токен доступу',
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: isLoading ? 'Надсилання...' : 'Надіслати посилання',
                      icon: Icons.send_outlined,
                      onPressed: isLoading ? null : _send,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => Navigator.pushReplacementNamed(
                            context, RouteNames.login),
                        icon: const Icon(Icons.arrow_back,
                            size: 18, color: AppColors.primary),
                        label: const Text(
                          'Повернутися до входу',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const SecurityNote(
            text: 'Захищено двофакторною аутентифікацією VolunteerHub',
          ),
        ],
      ),
    );
  }
}
