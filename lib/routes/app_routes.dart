import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../screens/auth/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/home/main_shell.dart';
import '../screens/home/home_screen.dart';
import '../screens/medicine/add_medicine_screen.dart';
import '../screens/medicine/dose_history_screen.dart';
import '../screens/stock/stock_screen.dart';
import '../screens/assistant/assistant_screen.dart';
import '../screens/caregiver/caregiver_screen.dart';
import '../screens/ar/ar_scan_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/settings/profile_screen.dart';
import '../screens/settings/notification_prefs_screen.dart';

class AppRoutes {
  static const splash         = '/';
  static const login          = '/login';
  static const signup         = '/signup';
  static const home           = '/home';
  static const addMedicine    = '/add-medicine';
  static const doseHistory    = '/dose-history';
  static const stock          = '/stock';
  static const assistant      = '/assistant';
  static const caregiver      = '/caregiver';
  static const arScan         = '/ar-scan';
  static const settings       = '/settings';
  static const profile        = '/profile';
  static const notifPrefs     = '/notification-preferences';

  static final router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(path: splash,      builder: (_, __) => const SplashScreen()),
      GoRoute(path: login,       builder: (_, __) => const LoginScreen()),
      GoRoute(path: signup,      builder: (_, __) => const SignupScreen()),
      GoRoute(path: arScan,      builder: (_, __) => const ArScanScreen()),
      GoRoute(path: settings,    builder: (_, __) => const SettingsScreen()),
      GoRoute(path: profile,     builder: (_, __) => const ProfileScreen()),
      GoRoute(path: notifPrefs,  builder: (_, __) => const NotificationPrefsScreen()),
      GoRoute(path: addMedicine, builder: (_, state) {
        final fromAR = state.uri.queryParameters['fromAR'] == 'true';
        return AddMedicineScreen(prefillFromAR: fromAR);
      }),
      GoRoute(path: doseHistory, builder: (_, __) => const DoseHistoryScreen()),

      // Main shell with bottom nav
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: home,       builder: (_, __) => const HomeScreen()),
          GoRoute(path: stock,      builder: (_, __) => const StockScreen()),
          GoRoute(path: assistant,  builder: (_, __) => const AssistantScreen()),
          GoRoute(path: caregiver,  builder: (_, __) => const CaregiverScreen()),
        ],
      ),
    ],
  );
}
