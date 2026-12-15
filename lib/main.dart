import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

class AppPalette {
  static const primary = Color(0xFF2563EB);
  static const primaryDeep = Color(0xFF1E3A8A);
  static const primaryLight = Color(0xFFEFF6FF);
  static const primarySoft = Color(0xFFDBEAFE);
  static const accentCyan = Color(0xFF0EA5E9);
  static const canvasLight = Color(0xFFF8FAFC);
  static const canvasDark = Color(0xFF0B1120);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceDark = Color(0xFF111827);
  static const borderLight = Color(0xFFE2E8F0);
  static const borderDark = Color(0xFF1E293B);
  static const textMain = Color(0xFF0F172A);
  static const textMuted = Color(0xFF64748B);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
}

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppPalette.primary,
    brightness: brightness,
  ).copyWith(
    primary: isDark ? const Color(0xFF3B82F6) : AppPalette.primary,
    secondary: AppPalette.accentCyan,
    surface: isDark ? AppPalette.surfaceDark : AppPalette.surfaceLight,
  );
  final borderColor = isDark ? AppPalette.borderDark : AppPalette.borderLight;
  final inputFill = isDark ? const Color(0xFF0F172A) : AppPalette.canvasLight;

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: isDark ? AppPalette.canvasDark : AppPalette.canvasLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPalette.primaryDeep,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppPalette.primary, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppPalette.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: isDark ? const Color(0xFF93C5FD) : AppPalette.primaryDeep,
        side: BorderSide(color: borderColor),
        minimumSize: const Size(0, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? AppPalette.surfaceDark : AppPalette.surfaceLight,
      indicatorColor: isDark ? const Color(0xFF1E3A8A) : AppPalette.primarySoft,
      elevation: 4,
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.init();
  runApp(ChangeNotifierProvider.value(value: state, child: const SmartRoomApp()));
}

class SmartRoomApp extends StatelessWidget {
  const SmartRoomApp({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'Voice IoT · NT532',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: state.theme,
      home: state.localSession || state.authenticated ? const HomeScreen() : const AuthScreen(),
    );
  }
}
