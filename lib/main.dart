// lib/main.dart
// App entry point, router definition, and Material 3 theme.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'screens/login_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(const ProviderScope(child: UniYoApp()));
}

// ── Router ────────────────────────────────────────────────────────────────────

final _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/app',   builder: (_, __) => const MainShell()),
    GoRoute(path: '/chat',  builder: (_, __) => const MainShell()),
  ],
);

// ── App ───────────────────────────────────────────────────────────────────────

class UniYoApp extends StatelessWidget {
  const UniYoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'UniYO',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: _theme(Brightness.light),
      themeMode: ThemeMode.light,
    );
  }
}

// ── Theme ─────────────────────────────────────────────────────────────────────

ThemeData _theme(Brightness brightness) {
  const seedColor = Color(0xFF0A66C2); // UniYO brand blue
  final cs = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.light,
    surface: Colors.white,
    onSurface: const Color(0xFF0F172A),
    primary: const Color(0xFF0A66C2),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
      headlineMedium: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
      titleLarge: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
      titleMedium: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
      titleSmall: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(color: Color(0xFF1E293B), fontSize: 14),
      bodyMedium: TextStyle(color: Color(0xFF334155), fontSize: 13),
      bodySmall: TextStyle(color: Color(0xFF64748B), fontSize: 12),
      labelLarge: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
    ),
    // Global input decoration — clean, high-contrast, colorful focus
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0A66C2), width: 1.8),
      ),
      labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
      floatingLabelStyle: const TextStyle(color: Color(0xFF0A66C2), fontWeight: FontWeight.w600),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF0F172A),
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}