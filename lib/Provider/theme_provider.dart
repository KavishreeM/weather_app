import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadTheme();
    return ThemeMode.system;
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool("isDark") ?? false;

    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleTheme() async {
    final isDarkMode = state == ThemeMode.dark;
    state = isDarkMode ? ThemeMode.light : ThemeMode.dark;

    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("isDark", !isDarkMode);
  }

  void setDarkMode() async {
    state = ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("isDark", true);
  }

  void setLightMode() async {
    state = ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("isDark", false);
  }
}

final themeNotifierProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  () => ThemeNotifier(),
);
