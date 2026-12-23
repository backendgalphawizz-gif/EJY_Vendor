import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sixvalley_vendor_app/theme/app_button_theme.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';

const _fontFamily = 'Ubuntu';

ThemeData dark = ThemeData(
  useMaterial3: false,
  fontFamily: _fontFamily,
  primaryColor: ColorResources.brandPrimary,
  brightness: Brightness.dark,
  highlightColor: const Color(0xFF252525),
  hintColor: const Color(0xFFA3A8B0),
  canvasColor: ColorResources.darkSurface,
  cardColor: ColorResources.darkSurface,
  dividerColor: ColorResources.darkBorder,
  scaffoldBackgroundColor: ColorResources.darkBackground,
  splashFactory: InkRipple.splashFactory,
  elevatedButtonTheme: AppButtonTheme.elevatedButtonTheme,
  textButtonTheme: AppButtonTheme.textButtonTheme,
  outlinedButtonTheme: AppButtonTheme.outlinedButtonTheme,
  floatingActionButtonTheme: AppButtonTheme.floatingActionButtonTheme,
  colorScheme: const ColorScheme.dark(
    error: Color(0xFFFF6B6B),
    primary: ColorResources.brandPrimary,
    secondary: Color(0xFFF40C1F),
    tertiary: Color(0xFF865C0A),
    tertiaryContainer: Color(0xFF6C7A8E),
    onTertiaryContainer: Color(0xFF0F5835),
    primaryContainer: Color(0xFF208458),
    secondaryContainer: Color(0xFFF2F2F2),
    surface: ColorResources.darkSurface,
    onSurface: ColorResources.darkTextPrimary,
    surfaceTint: Color(0xFFCDD1D4),
    onPrimary: Colors.white,
    onSecondary: Color(0xFFFC9926),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: ColorResources.darkTextPrimary),
    bodyMedium: TextStyle(color: ColorResources.darkTextPrimary),
    titleMedium: TextStyle(color: ColorResources.darkTextPrimary),
  ),
  iconTheme: const IconThemeData(color: ColorResources.darkTextPrimary),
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
    backgroundColor: ColorResources.darkSurface,
    selectedItemColor: ColorResources.brandPrimary,
    unselectedItemColor: Color(0xFF8E939B),
    type: BottomNavigationBarType.fixed,
    elevation: 0,
    selectedLabelStyle: TextStyle(
        fontFamily: _fontFamily, fontSize: 12, fontWeight: FontWeight.w600),
    unselectedLabelStyle: TextStyle(
        fontFamily: _fontFamily, fontSize: 12, fontWeight: FontWeight.w500),
  ),
  cardTheme: CardThemeData(
    color: ColorResources.darkSurface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      side: const BorderSide(color: ColorResources.darkBorder),
    ),
  ),
  dividerTheme: const DividerThemeData(
    color: ColorResources.darkBorder,
    thickness: 1,
    space: 1,
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      borderSide: const BorderSide(color: ColorResources.darkBorder),
    ),
    hintStyle: const TextStyle(
        fontFamily: _fontFamily, color: Color(0xFF7D838C), fontSize: 14),
    labelStyle: const TextStyle(
        fontFamily: _fontFamily, color: ColorResources.darkTextSecondary),
    floatingLabelStyle: const TextStyle(
        fontFamily: _fontFamily, color: ColorResources.brandPrimary),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: ColorResources.darkSurface,
    elevation: 8,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
    titleTextStyle: const TextStyle(
      fontFamily: _fontFamily,
      fontSize: Dimensions.fontSizeLarge,
      fontWeight: FontWeight.w600,
      color: ColorResources.darkTextPrimary,
    ),
    contentTextStyle: const TextStyle(
      fontFamily: _fontFamily,
      fontSize: Dimensions.fontSizeDefault,
      color: ColorResources.darkTextSecondary,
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
    unselectedLabelColor: ColorResources.darkTextSecondary,
    indicatorColor: ColorResources.brandPrimary,
    labelStyle: TextStyle(
        fontFamily: _fontFamily, fontSize: 14, fontWeight: FontWeight.w600),
    unselectedLabelStyle: TextStyle(
        fontFamily: _fontFamily, fontSize: 14, fontWeight: FontWeight.w400),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: ColorResources.darkSurfaceHigh,
    selectedColor: ColorResources.brandPrimary.withOpacity(.2),
    labelStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        color: ColorResources.darkTextPrimary),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusPill)),
    side: BorderSide.none,
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: ColorResources.brandPrimary,
    linearTrackColor: ColorResources.darkSurfaceHigh,
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? ColorResources.brandPrimary
            : const Color(0xFFBDBDBD)),
    trackColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? ColorResources.brandPrimary.withOpacity(.45)
            : const Color(0xFF4A4D52)),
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
            : ColorResources.darkTextSecondary),
  ),
  listTileTheme: const ListTileThemeData(
    iconColor: ColorResources.darkTextSecondary,
    contentPadding: EdgeInsets.symmetric(horizontal: Dimensions.space16),
  ),
  popupMenuTheme: PopupMenuThemeData(
    color: ColorResources.darkSurfaceHigh,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
  ),
  timePickerTheme: TimePickerThemeData(
    backgroundColor: ColorResources.darkSurface,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
  ),
  datePickerTheme: DatePickerThemeData(
    backgroundColor: ColorResources.darkSurface,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
  ),
);
