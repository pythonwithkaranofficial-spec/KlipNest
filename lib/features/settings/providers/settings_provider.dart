import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klipnest/core/constants/app_constants.dart';

// ─── Settings State ─────────────────────────────────────────

class SettingsState {
  final bool autoClean; // auto refresh statuses
  final int autoDeleteDays; // 0 = off, 7, 30, 90
  final ThemeMode themeMode;

  const SettingsState({
    this.autoClean = true,
    this.autoDeleteDays = 0,
    this.themeMode = ThemeMode.dark,
  });

  SettingsState copyWith({
    bool? autoClean,
    int? autoDeleteDays,
    ThemeMode? themeMode,
  }) {
    return SettingsState(
      autoClean: autoClean ?? this.autoClean,
      autoDeleteDays: autoDeleteDays ?? this.autoDeleteDays,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

// ─── Settings Notifier ──────────────────────────────────────

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = SettingsState(
      autoClean: prefs.getBool(AppConstants.prefAutoClean) ?? true,
      autoDeleteDays: prefs.getInt(AppConstants.prefAutoDelete) ?? 0,
      themeMode: _themeModeFromString(
        prefs.getString(AppConstants.prefThemeMode) ?? 'dark',
      ),
    );
  }

  Future<void> setAutoClean(bool enabled) async {
    state = state.copyWith(autoClean: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefAutoClean, enabled);
  }

  Future<void> setAutoDeleteDays(int days) async {
    state = state.copyWith(autoDeleteDays: days);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefAutoDelete, days);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefThemeMode, _themeModeToString(mode));
  }

  ThemeMode _themeModeFromString(String mode) {
    switch (mode) {
      case 'light': return ThemeMode.light;
      case 'dark': return ThemeMode.dark;
      default: return ThemeMode.system;
    }
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light: return 'light';
      case ThemeMode.dark: return 'dark';
      case ThemeMode.system: return 'system';
    }
  }
}

// ─── Providers ──────────────────────────────────────────────

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(settingsProvider).themeMode;
});
