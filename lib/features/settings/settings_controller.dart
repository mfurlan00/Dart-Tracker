import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:hive/hive.dart";

import '../../core/hive_adapters.dart';

class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.requireDoubleOut,
    this.lastBackup,
  });

  final ThemeMode themeMode;
  final bool requireDoubleOut;
  final DateTime? lastBackup;

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? requireDoubleOut,
    DateTime? lastBackup,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      requireDoubleOut: requireDoubleOut ?? this.requireDoubleOut,
      lastBackup: lastBackup ?? this.lastBackup,
    );
  }
}

final settingsControllerProvider = StateNotifierProvider<SettingsController, SettingsState>((ref) {
  final box = Hive.box(settingsBoxName);
  return SettingsController(box);
});

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController(this._box)
      : super(SettingsState(
          themeMode: _readThemeMode(_box),
          requireDoubleOut: _box.get('requireDoubleOut', defaultValue: true) as bool,
          lastBackup: _box.get('lastBackup') as DateTime?,
        ));

  final Box _box;

  static ThemeMode _readThemeMode(Box box) {
    final value = box.get('themeMode') as String?;
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    await _box.put('themeMode', mode.name);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> updateRequireDoubleOut(bool value) async {
    await _box.put('requireDoubleOut', value);
    state = state.copyWith(requireDoubleOut: value);
  }

  Future<void> recordBackup({String? content}) async {
    final now = DateTime.now();
    await _box.put('lastBackup', now);
    if (content != null) {
      await _box.put('backup_json_data', content);
    }
    state = state.copyWith(lastBackup: now);
  }

  String? get lastBackupJson => _box.get('backup_json_data') as String?;
}