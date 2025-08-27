import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color signatureRed = Color(0xFFBB1010);

class ThemeManager with ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeManager() {
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme(bool isDark) async {
    _isDarkMode = isDark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _isDarkMode);
  }

  ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        primaryColor: signatureRed,
        colorScheme: ColorScheme.light(
          primary: signatureRed,
          secondary: signatureRed,
        ),
      );

  ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        primaryColor: signatureRed,
        colorScheme: ColorScheme.dark(
          primary: signatureRed,
          secondary: signatureRed,
          surface: Colors.grey[900]!,
          background: Colors.grey[850]!,
        ),
        scaffoldBackgroundColor: Colors.grey[900],
        cardColor: Colors.grey[800],
      );
}