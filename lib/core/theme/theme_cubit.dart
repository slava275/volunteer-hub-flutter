import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/local_storage_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._storage) : super(_storage.getThemeMode());

  final LocalStorageService _storage;

  Future<void> toggleTheme() async {
    final next = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await _storage.setThemeMode(next);
    emit(next);
  }

  Future<void> setTheme(ThemeMode mode) async {
    await _storage.setThemeMode(mode);
    emit(mode);
  }
}
