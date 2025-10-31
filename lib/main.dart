import 'dart:ui'; // <-- вот эта строка нужна для PlatformDispatcher
import 'package:flutter/material.dart';
import 'services/api.dart';
import 'screens/login_page.dart';
import 'screens/register_page.dart';
import 'screens/home_page.dart';
import 'screens/meals_page.dart';
import 'screens/profile_page.dart';
import 'screens/onboarding_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Глушим все баги мыши/рендера на Flutter Web
  FlutterError.onError = (FlutterErrorDetails details) {
    final msg = details.exceptionAsString();
    if (msg.contains('MouseTracker') || msg.contains('RenderBox')) {
      return; // просто не показываем
    }
    FlutterError.presentError(details);
  };

  // Глушим низкоуровневые async ошибки
  PlatformDispatcher.instance.onError = (error, stack) {
    final msg = error.toString();
    if (msg.contains('MouseTracker') || msg.contains('RenderBox')) {
      return true; // подавлено
    }
    return false;
  };

  await Api.init();
  runApp(const FitFlowApp());
}

class FitFlowApp extends StatelessWidget {
  const FitFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF12121B);
    const surface = Color(0xFF1C1C27);
    const accent = Color(0xFFFF7A00);

    final theme = ThemeData(
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        background: bg,
        surface: surface,
      ),
      scaffoldBackgroundColor: bg,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white38),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: Color(0xFF282838),
        labelStyle: TextStyle(color: Colors.white),
      ),
    );

    return MaterialApp(
      title: 'FitFlow',
      debugShowCheckedModeBanner: false,
      theme: theme,
      initialRoute: Api.isAuthed ? '/' : '/auth',
      routes: {
        '/auth': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/': (_) => const HomePage(),
        '/meals': (_) => const MealsPage(),
        '/profile': (_) => const ProfilePage(),
        '/onboarding': (_) => const OnboardingPage(),
      },
    );
  }
}
