import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/theme/app_button_theme.dart';

ThemeData light = ThemeData(
  useMaterial3: false,
  fontFamily: 'TitilliumWeb',
  primaryColor: const Color(0xffFF3030),

  ///0xffFF3030  0xff1c4c9e
  bottomSheetTheme:
      const BottomSheetThemeData(backgroundColor: Colors.transparent),
  brightness: Brightness.light,
  highlightColor: Colors.white,
  hintColor: const Color(0xFF9E9E9E),
  disabledColor: const Color(0xFF343A40),
  canvasColor: const Color(0xFFFCFCFC),
  elevatedButtonTheme: AppButtonTheme.elevatedButtonTheme,
  textButtonTheme: AppButtonTheme.textButtonTheme,
  outlinedButtonTheme: AppButtonTheme.outlinedButtonTheme,
  floatingActionButtonTheme: AppButtonTheme.floatingActionButtonTheme,
  colorScheme: const ColorScheme.light(
      error: Color(0xFFFF5A5A),
      primary: Color(0xffFF3030),
      secondary: Color(0xFFf73033),
      tertiary: Color(0xFFF9D4A8),
      tertiaryContainer: Color(0xFFADC9F3),
      onTertiaryContainer: Color(0xFF33AF74),
      primaryContainer: Color(0xFF9AECC6),
      secondaryContainer: Color(0xFFF2F2F2),
      surface: Color(0xffbadff8),
      surfaceTint: Color(0xFF0087FF),
      onPrimary: Color(0xFF67AFFF),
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
  scaffoldBackgroundColor: Color(0xFFFCFCFC),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: Color(0xffFF3030),
    unselectedItemColor: Color(0xFF9E9E9E),
    type: BottomNavigationBarType.fixed,
    elevation: 8,
  ),
);
