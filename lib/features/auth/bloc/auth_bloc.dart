import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../repositories/auth_repository.dart';

// Події автентифікації
abstract class AuthEvent {}

class LoginSubmitted extends AuthEvent {
  LoginSubmitted({required this.email, required this.password});
  final String email;
  final String password;
}

class SignUpSubmitted extends AuthEvent {
  SignUpSubmitted({
    required this.email,
    required this.password,
    required this.fullName,
  });
  final String email;
  final String password;
  final String fullName;
}

class PasswordResetRequested extends AuthEvent {
  PasswordResetRequested({required this.email});
  final String email;
}

class LogoutRequested extends AuthEvent {}

class AuthErrorCleared extends AuthEvent {}

// Стани автентифікації
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {}

class AuthPasswordResetSent extends AuthState {
  AuthPasswordResetSent(this.email);
  final String email;
}

class AuthSignedOut extends AuthState {}

class AuthError extends AuthState {
  AuthError(this.message);
  final String message;
}

// BLoC автентифікації
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<LoginSubmitted>(_onLogin);
    on<SignUpSubmitted>(_onSignUp);
    on<PasswordResetRequested>(_onPasswordReset);
    on<LogoutRequested>(_onLogout);
    on<AuthErrorCleared>((_, emit) => emit(AuthInitial()));
  }

  final AuthRepository _authRepository;

  Future<void> _onLogin(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignUp(SignUpSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authRepository.signUp(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
      );
      emit(AuthAuthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onPasswordReset(
    PasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.sendPasswordResetEmail(email: event.email);
      emit(AuthPasswordResetSent(event.email));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authRepository.signOut();
      emit(AuthSignedOut());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
