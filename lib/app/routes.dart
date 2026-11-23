import 'package:flutter/material.dart';

import '../core/models/event_model.dart';
import '../core/models/task_model.dart';
import '../core/routes/route_names.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/events/event_create_edit_screen.dart';
import '../features/events/event_details_screen.dart';
import '../features/events/events_list_screen.dart';
import '../features/events/participants_list_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/tasks/create_assign_task_screen.dart';
import '../features/tasks/tasks_list_screen.dart';

class AppRoutes {
  AppRoutes._();

  static Map<String, WidgetBuilder> get routes => {
        RouteNames.login: (_) => const LoginScreen(),
        RouteNames.signUp: (_) => const SignUpScreen(),
        RouteNames.forgotPassword: (_) => const ForgotPasswordScreen(),
        RouteNames.dashboard: (_) => const DashboardScreen(),
        RouteNames.events: (_) => const EventsListScreen(),
        RouteNames.profile: (_) => const ProfileScreen(),
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.eventDetails:
        final eventId = settings.arguments as String? ?? 'EV-8821';
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => EventDetailsScreen(eventId: eventId),
        );
      case RouteNames.eventCreateEdit:
        final existingEvent = settings.arguments as EventModel?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => EventCreateEditScreen(existingEvent: existingEvent),
        );
      case RouteNames.participantsList:
        final eventId = settings.arguments as String? ?? 'EV-8821';
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ParticipantsListScreen(eventId: eventId),
        );
      case RouteNames.tasks:
        final eventId = settings.arguments as String?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => TasksListScreen(eventId: eventId),
        );
      case RouteNames.taskCreateEdit:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => CreateAssignTaskScreen(
            eventId: args?['eventId'] as String?,
            existingTask: args?['task'] as TaskModel?,
          ),
        );
      default:
        return null;
    }
  }
}
