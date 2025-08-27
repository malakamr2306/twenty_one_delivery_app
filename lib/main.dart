import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'wallet_screen.dart';
import 'collection_screen.dart';
import 'quests_screen.dart';
import 'profile_screen.dart';
import 'dart:io';
import 'schedule_screen.dart';
import 'inbox_screen.dart';
import 'recent_deliveries.dart';
import 'development_guidance.dart';
import 'safety_screen.dart';
import 'feedback_notes_screen.dart';
import 'privacy_policy_screen.dart';
import 'settings_screen.dart';

const Color signatureRed = Color(0xFFBB1010);

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

class ThemeNotifier with ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  ThemeNotifier() {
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
}

void main() {
  HttpOverrides.global = MyHttpOverrides();
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeNotifier(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> _getLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);

    return MaterialApp(
      title: '21 Minutes Delivery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.red,
          brightness: Brightness.light,
        ).copyWith(
          secondary: signatureRed,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: signatureRed,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.red,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.red,
          brightness: Brightness.dark,
        ).copyWith(
          secondary: signatureRed,
          surface: Colors.grey[900],
          background: Colors.grey[850],
        ),
        scaffoldBackgroundColor: Colors.grey[900],
        cardColor: Colors.grey[800],
        appBarTheme: const AppBarTheme(
          backgroundColor: signatureRed,
          foregroundColor: Colors.white,
        ),
      ),
      themeMode: themeNotifier.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: FutureBuilder<bool>(
        future: _getLoginStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (snapshot.hasError) {
            return const Scaffold(
              body: Center(child: Text('Error loading app')),
            );
          } else {
            final isLoggedIn = snapshot.data ?? false;
            return isLoggedIn ? const HomeScreen() : const LoginScreen();
          }
        },
      ),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/collection': (context) => const CollectionScreen(),
        '/quests': (context) => const QuestsScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/schedule': (context) => const ScheduleScreen(),
        '/inbox': (context) => const InboxScreen(),
        '/recentDeliveries': (context) => const RecentDeliveriesScreen(),
        '/developmentGuidance': (context) => const DevelopmentGuidanceScreen(),
        '/safety': (context) => const SafetyScreen(),
        '/feedbackNotes': (context) => const FeedbackNotesScreen(),
        '/privacyPolicy': (context) => PrivacyPolicyScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}