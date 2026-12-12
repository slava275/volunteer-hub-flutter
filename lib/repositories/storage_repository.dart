import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';

abstract class StorageRepository {
  Future<String> uploadImage({
    required Uint8List bytes,
    required String folder,
    required String fileName,
    String? contentType,
  });

  Future<void> deleteFile(String storagePath);
}

class SupabaseStorageRepository implements StorageRepository {
  SupabaseStorageRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  StorageFileApi get _bucket =>
      _client.storage.from(SupabaseConfig.mediaBucket);

  @override
  Future<String> uploadImage({
    required Uint8List bytes,
    required String folder,
    required String fileName,
    String? contentType,
  }) async {
    final safeName = _sanitizeFileName(fileName);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final cleanFolder = folder.replaceAll(RegExp(r'^/+|/+$'), '');
    final storagePath = '$cleanFolder/${timestamp}_$safeName';
    final mime = contentType ?? _guessMimeType(safeName);

    await _bucket.uploadBinary(
      storagePath,
      bytes,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _bucket.getPublicUrl(storagePath);
  }

  @override
  Future<void> deleteFile(String storagePath) async {
    await _bucket.remove([storagePath]);
  }

  String _sanitizeFileName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'image.jpg';
    final sanitized = trimmed.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    return sanitized.isEmpty ? 'image.jpg' : sanitized;
  }

  String _guessMimeType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}
