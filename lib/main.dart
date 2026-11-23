import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app/routes.dart';
import 'core/routes/route_names.dart';
import 'core/services/local_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/events/bloc/events_bloc.dart';
import 'features/profile/bloc/profile_bloc.dart';
import 'features/tasks/bloc/tasks_bloc.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'repositories/events_repository.dart';
import 'repositories/tasks_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final localStorage = await LocalStorageService.init();

  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://99ef24027a51626ad3162d6decd21399@o4512363054235648.ingest.de.sentry.io/4512363061510225';
      options.tracesSampleRate = 1.0;
    },
    appRunner: () => runApp(VolunteerHubApp(localStorage: localStorage)),
  );
}

class VolunteerHubApp extends StatelessWidget {
  const VolunteerHubApp({super.key, required this.localStorage});

  final LocalStorageService localStorage;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: localStorage),
        RepositoryProvider.value(value: AuthRepository.instance),
        RepositoryProvider(create: (_) => EventsRepository()),
        RepositoryProvider(create: (_) => TasksRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                ThemeCubit(context.read<LocalStorageService>()),
          ),
          BlocProvider(
            create: (context) => AuthBloc(context.read<AuthRepository>()),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(
              context.read<AuthRepository>(),
              context.read<LocalStorageService>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                EventsBloc(context.read<EventsRepository>())..add(LoadEvents()),
          ),
          BlocProvider(
            create: (context) =>
                TasksBloc(context.read<TasksRepository>())..add(LoadTasks()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'VolunteerHub',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              initialRoute: RouteNames.login,
              routes: AppRoutes.routes,
              onGenerateRoute: AppRoutes.onGenerateRoute,
            );
          },
        ),
      ),
    );
  }
}
