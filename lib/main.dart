import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/routes.dart';
import 'core/config/supabase_config.dart';
import 'core/routes/route_names.dart';
import 'core/services/local_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/events/bloc/events_bloc.dart';
import 'features/media/bloc/media_upload_bloc.dart';
import 'features/profile/bloc/profile_bloc.dart';
import 'features/tasks/bloc/tasks_bloc.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'repositories/events_repository.dart';
import 'repositories/storage_repository.dart';
import 'repositories/tasks_repository.dart';
import 'repositories/users_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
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
    final isAuthenticated = AuthRepository.instance.currentUser != null;

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: localStorage),
        RepositoryProvider.value(value: AuthRepository.instance),
        RepositoryProvider<UsersRepository>(
          create: (_) => FirestoreUsersRepository(),
        ),
        RepositoryProvider<EventsRepository>(
          create: (_) => FirestoreEventsRepository(),
        ),
        RepositoryProvider<TasksRepository>(
          create: (_) => FirestoreTasksRepository(),
        ),
        RepositoryProvider<StorageRepository>(
          create: (_) => SupabaseStorageRepository(),
        ),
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
            create: (context) {
              final bloc = ProfileBloc(
                context.read<AuthRepository>(),
                context.read<UsersRepository>(),
                context.read<LocalStorageService>(),
              );
              if (isAuthenticated) bloc.add(LoadProfile());
              return bloc;
            },
          ),
          BlocProvider(
            create: (context) {
              final bloc = EventsBloc(context.read<EventsRepository>());
              if (isAuthenticated) bloc.add(LoadEvents());
              return bloc;
            },
          ),
          BlocProvider(
            create: (context) {
              final bloc = TasksBloc(
                context.read<TasksRepository>(),
                context.read<EventsRepository>(),
              );
              if (isAuthenticated) bloc.add(LoadTasks());
              return bloc;
            },
          ),
          BlocProvider(
            create: (context) =>
                MediaUploadBloc(context.read<StorageRepository>()),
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
              initialRoute:
                  isAuthenticated ? RouteNames.dashboard : RouteNames.login,
              routes: AppRoutes.routes,
              onGenerateRoute: AppRoutes.onGenerateRoute,
            );
          },
        ),
      ),
    );
  }
}
