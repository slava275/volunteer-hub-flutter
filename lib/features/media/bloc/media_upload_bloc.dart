import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../repositories/storage_repository.dart';

// Події завантаження медіафайлів
abstract class MediaUploadEvent {}

class UploadImageRequested extends MediaUploadEvent {
  UploadImageRequested({
    required this.bytes,
    required this.folder,
    required this.fileName,
    this.contentType,
    this.targetKey,
  });

  final Uint8List bytes;
  final String folder;
  final String fileName;
  final String? contentType;

  /// Додатковий ключ, щоб розрізняти, який екран ініціював завантаження
  /// (наприклад, 'avatar' або 'event_cover').
  final String? targetKey;
}

class ResetMediaUpload extends MediaUploadEvent {}

// Стани завантаження медіафайлів
abstract class MediaUploadState {}

class MediaUploadInitial extends MediaUploadState {}

class MediaUploadInProgress extends MediaUploadState {
  MediaUploadInProgress({this.targetKey});
  final String? targetKey;
}

class MediaUploadSuccess extends MediaUploadState {
  MediaUploadSuccess({required this.downloadUrl, this.targetKey});
  final String downloadUrl;
  final String? targetKey;
}

class MediaUploadFailure extends MediaUploadState {
  MediaUploadFailure({required this.message, this.targetKey});
  final String message;
  final String? targetKey;
}

// BLoC для взаємодії із хмарним сховищем файлів (Supabase Storage)
class MediaUploadBloc extends Bloc<MediaUploadEvent, MediaUploadState> {
  MediaUploadBloc(this._storageRepository) : super(MediaUploadInitial()) {
    on<UploadImageRequested>(_onUploadImage);
    on<ResetMediaUpload>((_, emit) => emit(MediaUploadInitial()));
  }

  final StorageRepository _storageRepository;

  Future<void> _onUploadImage(
    UploadImageRequested event,
    Emitter<MediaUploadState> emit,
  ) async {
    emit(MediaUploadInProgress(targetKey: event.targetKey));
    try {
      const maxBytes = 5 * 1024 * 1024; // 5 МБ
      if (event.bytes.lengthInBytes > maxBytes) {
        emit(
          MediaUploadFailure(
            message: 'Файл занадто великий. Максимальний розмір — 5 МБ.',
            targetKey: event.targetKey,
          ),
        );
        return;
      }

      final url = await _storageRepository.uploadImage(
        bytes: event.bytes,
        folder: event.folder,
        fileName: event.fileName,
        contentType: event.contentType,
      );

      emit(
        MediaUploadSuccess(
          downloadUrl: url,
          targetKey: event.targetKey,
        ),
      );
    } catch (e) {
      emit(
        MediaUploadFailure(
          message: 'Не вдалося завантажити файл у хмарне сховище: $e',
          targetKey: event.targetKey,
        ),
      );
    }
  }
}
