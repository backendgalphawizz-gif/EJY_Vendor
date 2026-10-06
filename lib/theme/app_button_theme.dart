import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';

class AppButtonTheme {
  static const Color primary = Color(0xffFF3030);

  static const TextStyle _labelStyle = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: Dimensions.fontSizeDefault,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );

  static final OutlinedBorder _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
  );

  static ButtonStyle get primaryStyle => ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: primary.withOpacity(0.45),
        disabledForegroundColor: Colors.white70,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.space20, vertical: Dimensions.space12),
        textStyle: _labelStyle,
        shape: _shape,
      );

  /// Filled red style for TextButton/OutlinedButton call sites that should
  /// keep looking like a primary button.
  static ButtonStyle get filledStyle => TextButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: primary.withOpacity(0.45),
        disabledForegroundColor: Colors.white70,
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.space20, vertical: Dimensions.space12),
        textStyle: _labelStyle,
        shape: _shape,
      );

  static ElevatedButtonThemeData get elevatedButtonTheme =>
      ElevatedButtonThemeData(style: primaryStyle);

  static TextButtonThemeData get textButtonTheme => TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          disabledForegroundColor: primary.withOpacity(0.45),
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.space12, vertical: Dimensions.space8),
          textStyle: _labelStyle,
          shape: _shape,
        ),
      );

  static OutlinedButtonThemeData get outlinedButtonTheme =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          disabledForegroundColor: primary.withOpacity(0.45),
          side: const BorderSide(color: primary, width: 1.2),
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.space20, vertical: Dimensions.space12),
          textStyle: _labelStyle,
          shape: _shape,
        ),
      );

  static FloatingActionButtonThemeData get floatingActionButtonTheme =>
      FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
      );
}
