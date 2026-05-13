import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/splash/splash_screen.dart';
import '../features/welcome/welcome_screen.dart';
import '../features/home/home_screen.dart';
import '../features/maps/maps_screen.dart';
import '../features/qibla/qibla_screen.dart';
import '../features/prayers/prayers_screen.dart';
import '../features/duas/duas_screen.dart';
import '../features/trips/trips_screen.dart';
import '../features/safety_mode/safety_mode_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/developer_contact/developer_contact_screen.dart';
import '../features/about/about_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String home = '/home';
  static const String maps = '/maps';
  static const String qibla = '/qibla';
  static const String prayers = '/prayers';
  static const String duas = '/duas';
  static const String trips = '/trips';
  static const String safetyMode = '/safety-mode';
  static const String settings = '/settings';
  static const String developerContact = '/developer-contact';
  static const String about = '/about';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.maps,
        builder: (context, state) => const MapsScreen(),
      ),
      GoRoute(
        path: AppRoutes.qibla,
        builder: (context, state) => const QiblaScreen(),
      ),
      GoRoute(
        path: AppRoutes.prayers,
        builder: (context, state) => const PrayersScreen(),
      ),
      GoRoute(
        path: AppRoutes.duas,
        builder: (context, state) => const DuasScreen(),
      ),
      GoRoute(
        path: AppRoutes.trips,
        builder: (context, state) => const TripsScreen(),
      ),
      GoRoute(
        path: AppRoutes.safetyMode,
        builder: (context, state) => const SafetyModeScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.developerContact,
        builder: (context, state) => const DeveloperContactScreen(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri}')),
    ),
  );
});
