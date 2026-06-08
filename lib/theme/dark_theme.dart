import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/theme/app_button_theme.dart';

ThemeData dark = ThemeData(
  useMaterial3: false,
  fontFamily: 'TitilliumWeb',
  primaryColor: const Color(0xffFF3030),
  brightness: Brightness.dark,
  bottomSheetTheme:
      const BottomSheetThemeData(backgroundColor: Colors.transparent),
  highlightColor: const Color(0xFF252525),
  hintColor: const Color(0xFFc7c7c7),
  elevatedButtonTheme: AppButtonTheme.elevatedButtonTheme,
  textButtonTheme: AppButtonTheme.textButtonTheme,
  outlinedButtonTheme: AppButtonTheme.outlinedButtonTheme,
  floatingActionButtonTheme: AppButtonTheme.floatingActionButtonTheme,
  colorScheme: const ColorScheme.dark(
      primary: Color(0xffFF3030),
      secondary: Color(0xFFF40C1F),
      tertiary: Color(0xFF865C0A),
      tertiaryContainer: Color(0xFF6C7A8E),
      onTertiaryContainer: Color(0xFF0F5835),
      primaryContainer: Color(0xFF208458),
      secondaryContainer: Color(0xFFF2F2F2),
      surface: Color(0xffFF3030),
      surfaceTint: Color(0xFFCDD1D4),
      onPrimary: Color(0xFF1455AC),
      onSecondary: Color(0xFFFC9926)),
  pageTransitionsTheme: const PageTransitionsTheme(builders: {
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
  }),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xffFF3030),
    foregroundColor: Colors.white,
    iconTheme: IconThemeData(color: Colors.white),
    actionsIconTheme: IconThemeData(color: Colors.white),
    elevation: 0,
  ),
  scaffoldBackgroundColor: Color(0xFF121212),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Color(0xFF1E1E1E),
    selectedItemColor: Color(0xffFF3030),
    unselectedItemColor: Color(0xFF9E9E9E),
    type: BottomNavigationBarType.fixed,
    elevation: 8,
  ),
);
