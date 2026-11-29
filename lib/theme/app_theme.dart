import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Single source of truth for the app look. Colors/shapes are the ones the app
/// already used (orange #F7941D, 10px radius); this only centralises them and
/// adds consistent feedback widgets (snackbars, dialogs, progress, transitions).
class AppTheme {
  static const Color orange = Color(0xFFF7941D);
  static const Color orangeSoft = Color(0xFFFFD8B0);
  static const Color green = Color(0xFF00793F);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: orange,
      brightness: Brightness.light,
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderSide: BorderSide(color: c, width: w),
          borderRadius: BorderRadius.circular(10),
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Cairo',
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.white,
      primaryColor: orange,
      highlightColor: orange.withValues(alpha: 0.08),
      splashColor: orange.withValues(alpha: 0.12),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: orange,
        selectionColor: orangeSoft,
        selectionHandleColor: orange,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: orange),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: orange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: orange.withValues(alpha: 0.45),
          disabledForegroundColor: Colors.white70,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: orange),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: Colors.black),
        enabledBorder: border(orange),
        focusedBorder: border(orange, 2),
        errorBorder: border(const Color(0xFFC62828)),
        focusedErrorBorder: border(const Color(0xFFC62828), 2),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF333333),
        contentTextStyle: const TextStyle(fontFamily: 'Cairo', color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      // One smooth transition on every platform instead of per-OS defaults
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
