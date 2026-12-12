import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/bloc/auth_bloc.dart';
import '../../repositories/auth_repository.dart';
import '../config/app_config.dart';
import '../routes/route_names.dart';
import '../theme/app_colors.dart';
import '../theme/theme_cubit.dart';
import 'tonal_button.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final user = AuthRepository.instance.currentUser;
    final displayName = user?.displayName?.trim() ?? '';
    final initials = displayName.isNotEmpty
        ? displayName
            .substring(0, displayName.length >= 2 ? 2 : 1)
            .toUpperCase()
        : 'ОК';
    final photoUrl = user?.photoURL;
    final themeMode = context.watch<ThemeCubit>().state;

    return AppBar(
      toolbarHeight: 72,
      backgroundColor: AppColors.backgroundOf(context),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          Icon(
            Icons.volunteer_activism,
            color: AppColors.isDark(context) ? AppColors.tonal : AppColors.primary,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              AppConfig.current.appName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 18 : 24,
                color: AppColors.isDark(context)
                    ? AppColors.tonal
                    : AppColors.primary,
              ),
            ),
          ),
          if (AppConfig.current.isDev) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.deepOrange.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.deepOrange),
              ),
              child: const Text(
                'DEV',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.deepOrange,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Пошук заходів',
          onPressed: () =>
              Navigator.pushReplacementNamed(context, RouteNames.events),
          icon: Icon(Icons.search, color: AppColors.textSecondaryOf(context)),
        ),
        IconButton(
          tooltip: themeMode == ThemeMode.dark ? 'Світла тема' : 'Темна тема',
          onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          icon: Icon(
            themeMode == ThemeMode.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            color: AppColors.textSecondaryOf(context),
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 4),
          TonalButton(
            label: 'Створити',
            icon: Icons.add,
            compact: true,
            onPressed: () =>
                Navigator.pushNamed(context, RouteNames.eventCreateEdit),
          ),
        ],
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Вийти',
          onPressed: () {
            context.read<AuthBloc>().add(LogoutRequested());
            Navigator.of(context)
                .pushNamedAndRemoveUntil(RouteNames.login, (route) => false);
          },
          icon: const Icon(Icons.logout, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 4),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () =>
              Navigator.pushReplacementNamed(context, RouteNames.profile),
          child: photoUrl != null && photoUrl.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    photoUrl,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _fallbackAvatar(initials),
                  ),
                )
              : _fallbackAvatar(initials),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _fallbackAvatar(String initials) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: AppColors.tonal,
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
