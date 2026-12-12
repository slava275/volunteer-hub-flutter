import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/participant_model.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/users_repository.dart';

// Події профілю
abstract class ProfileEvent {}

class LoadProfile extends ProfileEvent {}

class UpdateProfileSubmitted extends ProfileEvent {
  UpdateProfileSubmitted({
    required this.displayName,
    required this.phone,
    required this.birthDate,
  });

  final String displayName;
  final String phone;
  final String birthDate;
}

class UpdateAvatarSubmitted extends ProfileEvent {
  UpdateAvatarSubmitted(this.photoUrl);
  final String photoUrl;
}

class ChangePasswordSubmitted extends ProfileEvent {
  ChangePasswordSubmitted({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}

// Стани профілю
class ProfileState {
  const ProfileState({
    this.displayName = '',
    this.email = '',
    this.phone = '+380 50 123 4567',
    this.birthDate = '14.05.1992',
    this.photoUrl,
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  final String displayName;
  final String email;
  final String phone;
  final String birthDate;
  final String? photoUrl;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  ProfileState copyWith({
    String? displayName,
    String? email,
    String? phone,
    String? birthDate,
    String? photoUrl,
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
  }) {
    return ProfileState(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      birthDate: birthDate ?? this.birthDate,
      photoUrl: photoUrl ?? this.photoUrl,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(
    this._authRepository,
    this._usersRepository,
    this._storage,
  ) : super(const ProfileState()) {
    on<LoadProfile>(_onLoad);
    on<UpdateProfileSubmitted>(_onUpdateProfile);
    on<UpdateAvatarSubmitted>(_onUpdateAvatar);
    on<ChangePasswordSubmitted>(_onChangePassword);
  }

  final AuthRepository _authRepository;
  final UsersRepository _usersRepository;
  final LocalStorageService _storage;

  Future<void> _onLoad(LoadProfile event, Emitter<ProfileState> emit) async {
    final user = _authRepository.currentUser;
    if (user == null) {
      emit(
        state.copyWith(
          displayName: 'Волонтер',
          email: '',
          phone: _storage.getUserPhone(),
          birthDate: _storage.getUserBirthDate(),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        displayName: user.displayName ?? 'Волонтер',
        email: user.email ?? '',
        phone: _storage.getUserPhone(),
        birthDate: _storage.getUserBirthDate(),
        photoUrl: user.photoURL,
      ),
    );

    try {
      final profile = await _usersRepository.ensureUserProfile(
        uid: user.uid,
        email: user.email ?? '',
        fullName: user.displayName,
        phone: _storage.getUserPhone(),
        birthDate: _storage.getUserBirthDate(),
        avatarUrl: user.photoURL,
      );

      emit(
        state.copyWith(
          isLoading: false,
          displayName: profile.fullName,
          email: profile.email.isNotEmpty ? profile.email : (user.email ?? ''),
          phone: profile.phone.isNotEmpty
              ? profile.phone
              : _storage.getUserPhone(),
          birthDate: profile.birthDate.isNotEmpty
              ? profile.birthDate
              : _storage.getUserBirthDate(),
          photoUrl: profile.avatarUrl ?? user.photoURL,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Не вдалося синхронізувати профіль: $e',
        ),
      );
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfileSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _authRepository.updateProfile(displayName: event.displayName);
      await _storage.setUserPhone(event.phone);
      await _storage.setUserBirthDate(event.birthDate);

      final user = _authRepository.currentUser;
      if (user != null) {
        await _usersRepository.saveUserProfile(
          ParticipantModel(
            id: user.uid,
            fullName: event.displayName,
            phone: event.phone,
            email: user.email ?? state.email,
            birthDate: event.birthDate,
            role: 'Координатор',
            avatarUrl: state.photoUrl ?? user.photoURL,
          ),
        );
      }

      emit(
        state.copyWith(
          isLoading: false,
          displayName: user?.displayName ?? event.displayName,
          phone: event.phone,
          birthDate: event.birthDate,
          successMessage: 'Дані профілю успішно оновлено',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdateAvatar(
    UpdateAvatarSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _authRepository.updateProfile(photoUrl: event.photoUrl);
      final user = _authRepository.currentUser;
      if (user != null) {
        await _usersRepository.updateAvatarUrl(user.uid, event.photoUrl);
      }
      emit(
        state.copyWith(
          isLoading: false,
          photoUrl: user?.photoURL ?? event.photoUrl,
          successMessage: 'Фото профілю оновлено',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onChangePassword(
    ChangePasswordSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _authRepository.updatePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      emit(
        state.copyWith(
          isLoading: false,
          successMessage: 'Пароль успішно змінено',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
