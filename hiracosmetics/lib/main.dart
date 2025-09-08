import 'package:firebase_core/firebase_core.dart';
import 'package:hiracosmetics/core/configs/theme/theme_provider.dart';
import 'package:hiracosmetics/core/constants/constants.dart';
import 'package:hiracosmetics/features/auth/presentation/controller/auth/auth_provider.dart';
import 'package:hiracosmetics/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/configs/router-configs/router.dart';
import 'features/onboarding/presentation/onboarding/onboarding_provider.dart';
// import 'features/auth/presentation/controller/auth/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sh = await SharedPreferences.getInstance();
  final hasSeenOnboarding = sh.get(hasOnboardingInitialized) as bool?;
  await _initializeFirebase();
  runApp(
    ProviderScope(
      overrides: [
        hasSeenOnboardingProvider.overrideWith(
          (ref) => hasSeenOnboarding ?? false,
        ),
      ],
      child: const MyApp(),
    ),
  );
}

Future<void> _initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasOnboardingSeen = ref.watch(hasSeenOnboardingProvider);
    final user = ref.watch(authNotifierProvider);
    final router = ref.watch(routeProvider);
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Hira Cosmetics',

      // Dark theme (keep exactly as before)
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          secondary: Colors.white70,
          onSecondary: Color(0xFF0D1344),
          surface: Color(0xFF1A237E),
          onSurface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1344),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A237E),
          elevation: 0,
        ),
        cardTheme: CardTheme(
          color: const Color(0xFF1A237E),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: Colors.white.withOpacity(0.1),
          backgroundColor: const Color(0xFF1A237E),
        ),
      ),

      // Light theme (opposite of dark)
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF1A237E),
          secondary: Color.fromARGB(255, 148, 145, 145),
          onSecondary: Color.fromARGB(255, 241, 239, 239),
          surface: Color.fromARGB(255, 236, 234, 234),
          onSurface: Color.fromARGB(255, 63, 61, 61),
        ),
        scaffoldBackgroundColor: const Color.fromARGB(255, 234, 230, 230),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 20),
        ),
        cardTheme: CardTheme(
          color: const Color.fromARGB(255, 241, 239, 239),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: Colors.black.withOpacity(0.1),
          backgroundColor: Colors.white,
        ),
      ),

      themeMode: themeMode,
      routeInformationProvider: router.routeInformationProvider,
      routeInformationParser: router.routeInformationParser,
      routerDelegate: router.routerDelegate,
    );
  }
}
