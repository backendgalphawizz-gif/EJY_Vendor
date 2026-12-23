import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sixvalley_vendor_app/theme/app_button_theme.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';

const _fontFamily = 'Ubuntu';

ThemeData light = ThemeData(
  useMaterial3: false,
  fontFamily: _fontFamily,
  primaryColor: ColorResources.brandPrimary,
  brightness: Brightness.light,
  highlightColor: Colors.white,
  hintColor: const Color(0xFF868B94),
  disabledColor: const Color(0xFF343A40),
  canvasColor: const Color(0xFFFCFCFC),
  cardColor: ColorResources.lightSurface,
  dividerColor: ColorResources.lightBorder,
  scaffoldBackgroundColor: ColorResources.lightBackground,
  splashFactory: InkRipple.splashFactory,
  elevatedButtonTheme: AppButtonTheme.elevatedButtonTheme,
  textButtonTheme: AppButtonTheme.textButtonTheme,
  outlinedButtonTheme: AppButtonTheme.outlinedButtonTheme,
  floatingActionButtonTheme: AppButtonTheme.floatingActionButtonTheme,
  colorScheme: const ColorScheme.light(
    error: ColorResources.danger,
    primary: ColorResources.brandPrimary,
    secondary: Color(0xFFF73033),
    tertiary: Color(0xFFF9D4A8),
    tertiaryContainer: Color(0xFFADC9F3),
    onTertiaryContainer: Color(0xFF33AF74),
    primaryContainer: Color(0xFF9AECC6),
    secondaryContainer: Color(0xFFF2F2F2),
    surface: ColorResources.lightSurface,
    onSurface: ColorResources.lightTextPrimary,
    surfaceTint: Color(0xFF0087FF),
    onPrimary: Colors.white,
    onSecondary: Color(0xFFFC9926),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: ColorResources.lightTextPrimary),
    bodyMedium: TextStyle(color: ColorResources.lightTextPrimary),
    titleMedium: TextStyle(color: ColorResources.lightTextPrimary),
  ),
  iconTheme: const IconThemeData(color: ColorResources.lightTextPrimary),
  pageTransitionsTheme: const PageTransitionsTheme(builders: {
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
  }),
  appBarTheme: const AppBarTheme(
    backgroundColor: ColorResources.brandPrimary,
    foregroundColor: Colors.white,
    iconTheme: IconThemeData(color: Colors.white),
    actionsIconTheme: IconThemeData(color: Colors.white),
    elevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: ColorResources.brandPrimary,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    titleTextStyle: TextStyle(
      fontFamily: _fontFamily,
      fontSize: Dimensions.fontSizeLarge,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
  ),
  bottomSheetTheme:
      const BottomSheetThemeData(backgroundColor: Colors.transparent),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: ColorResources.lightSurface,
    selectedItemColor: ColorResources.brandPrimary,
    unselectedItemColor: Color(0xFF8A8F98),
    type: BottomNavigationBarType.fixed,
    elevation: 0,
    selectedLabelStyle: TextStyle(
        fontFamily: _fontFamily, fontSize: 12, fontWeight: FontWeight.w600),
    unselectedLabelStyle: TextStyle(
        fontFamily: _fontFamily, fontSize: 12, fontWeight: FontWeight.w500),
  ),
  cardTheme: CardThemeData(
    color: ColorResources.lightSurface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      side: const BorderSide(color: ColorResources.lightBorder),
    ),
  ),
  dividerTheme: const DividerThemeData(
    color: ColorResources.lightBorder,
    thickness: 1,
    space: 1,
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      borderSide: const BorderSide(color: ColorResources.lightBorder),
    ),
    hintStyle: const TextStyle(
        fontFamily: _fontFamily, color: Color(0xFF9AA0A8), fontSize: 14),
    labelStyle: const TextStyle(
        fontFamily: _fontFamily, color: ColorResources.lightTextSecondary),
    floatingLabelStyle: const TextStyle(
        fontFamily: _fontFamily, color: ColorResources.brandPrimary),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: ColorResources.lightSurface,
    elevation: 8,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
    titleTextStyle: const TextStyle(
      fontFamily: _fontFamily,
      fontSize: Dimensions.fontSizeLarge,
      fontWeight: FontWeight.w600,
      color: ColorResources.lightTextPrimary,
    ),
    contentTextStyle: const TextStyle(
      fontFamily: _fontFamily,
      fontSize: Dimensions.fontSizeDefault,
      color: ColorResources.lightTextSecondary,
      height: 1.4,
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    elevation: 2,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
    contentTextStyle:
        const TextStyle(fontFamily: _fontFamily, color: Colors.white),
  ),
  tabBarTheme: const TabBarThemeData(
    labelColor: ColorResources.brandPrimary,
    unselectedLabelColor: ColorResources.lightTextSecondary,
    indicatorColor: ColorResources.brandPrimary,
    labelStyle: TextStyle(
        fontFamily: _fontFamily, fontSize: 14, fontWeight: FontWeight.w600),
    unselectedLabelStyle: TextStyle(
        fontFamily: _fontFamily, fontSize: 14, fontWeight: FontWeight.w400),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: const Color(0xFFF2F4F7),
    selectedColor: ColorResources.brandPrimaryTint,
    labelStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        color: ColorResources.lightTextPrimary),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusPill)),
    side: BorderSide.none,
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: ColorResources.brandPrimary,
    linearTrackColor: Color(0xFFF2F4F7),
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? ColorResources.brandPrimary
            : const Color(0xFFF5F5F5)),
    trackColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? ColorResources.brandPrimary.withOpacity(.4)
            : const Color(0xFFCFD3D9)),
  ),
  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? ColorResources.brandPrimary
            : null),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
  ),
  radioTheme: RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? ColorResources.brandPrimary
            : ColorResources.lightTextSecondary),
  ),
  listTileTheme: const ListTileThemeData(
    iconColor: ColorResources.lightTextSecondary,
    contentPadding: EdgeInsets.symmetric(horizontal: Dimensions.space16),
  ),
  popupMenuTheme: PopupMenuThemeData(
    color: ColorResources.lightSurface,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
  ),
  timePickerTheme: TimePickerThemeData(
    backgroundColor: ColorResources.lightSurface,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
  ),
  datePickerTheme: DatePickerThemeData(
    backgroundColor: ColorResources.lightSurface,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
  ),
);
