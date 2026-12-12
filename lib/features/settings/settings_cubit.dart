import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/key_value_store.dart';

/// Appearance preference. Follows the system setting until the customer
/// picks light or dark in the app; the choice is remembered between launches.
class SettingsCubit extends Cubit<ThemeMode> {
  SettingsCubit(this._store) : super(_decode(_store.read(_themeKey)));

  static const _themeKey = 'theme_mode';

  final KeyValueStore _store;

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await _store.write(_themeKey, mode.name);
  }

  static ThemeMode _decode(String? value) => ThemeMode.values.firstWhere(
        (mode) => mode.name == value,
        orElse: () => ThemeMode.system,
      );
}
