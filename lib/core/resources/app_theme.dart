import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'colors_manager.dart';

/// ClassTrack light theme (no dark mode).
/// Tokens come from the Figma file: Inter font, primary #2563EB,
/// radius 12 (inputs) / 14 (buttons) / 16 (cards) / 24 (bottom sheet),
/// buttons 52 high, bottom nav with labels.
///
/// Use ScreenUtilInit(designSize: Size(390, 844)) so .sp/.h/.w/.r match Figma.
abstract class AppTheme {

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: color, width: width),
      );

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: ColorsManager.BackgroundColor,

    colorScheme: const ColorScheme.light(
      primary: ColorsManager.primaryColor,
      onPrimary: ColorsManager.white,
      secondary: ColorsManager.primaryLightColor,
      onSecondary: ColorsManager.primaryColor,
      tertiary: ColorsManager.Success,
      surface: ColorsManager.white,
      onSurface: ColorsManager.Ink,
      error: ColorsManager.Danger,
      onError: ColorsManager.white,
      outline: ColorsManager.Line,
    ),

    iconTheme: const IconThemeData(color: ColorsManager.Ink),

    appBarTheme: AppBarThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      iconTheme: const IconThemeData(color: ColorsManager.Ink),
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.Ink,
      ),
    ),

    // Figma type scale
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34.sp,
        fontWeight: FontWeight.w700,
        color: ColorsManager.Ink,
      ),
      headlineMedium: TextStyle(
        fontSize: 26.sp,
        fontWeight: FontWeight.w700,
        color: ColorsManager.Ink,
      ),
      titleLarge: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.Ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.Ink,
      ),
      titleSmall: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.Ink,
      ),
      bodyLarge: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w400,
        color: ColorsManager.Ink,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: ColorsManager.Ink,
      ),
      bodySmall: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        color: ColorsManager.Muted,
      ),
      labelLarge: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.white,
      ),
      labelMedium: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: ColorsManager.Ink,
      ),
      labelSmall: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.Muted,
      ),
    ),

    // Primary button (Button/Primary in Figma)
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorsManager.primaryColor,
        foregroundColor:ColorsManager.white,
        disabledBackgroundColor:
        ColorsManager.primaryColor.withValues(alpha: 0.4),
        disabledForegroundColor: ColorsManager.white,
        elevation: 0,
        minimumSize: Size(double.infinity, 52.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        textStyle: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Secondary button (white + primary border)
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: ColorsManager.white,
        foregroundColor: ColorsManager.primaryColor,
        minimumSize: Size(double.infinity, 52.h),
        side: const BorderSide(
          color: ColorsManager.primaryColor,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        textStyle: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Soft button (Button/Soft: light blue fill + primary text)
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ColorsManager.primaryLightColor,
        foregroundColor: ColorsManager.primaryColor,
        minimumSize: Size(double.infinity, 52.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        textStyle: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Links like "Forgot password?", "Register"
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ColorsManager.primaryColor,
        textStyle: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Input box: white, 1px Line border, radius 12
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ColorsManager.white,
      contentPadding:
      EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      hintStyle: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w400,
        color: ColorsManager.Muted,
      ),
      errorStyle: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        color: ColorsManager.Danger,
      ),
      prefixIconColor: ColorsManager.Muted,
      suffixIconColor: ColorsManager.Muted,
      border: _border(ColorsManager.Line),
      enabledBorder: _border(ColorsManager.Line),
      focusedBorder: _border(ColorsManager.primaryColor, 1.5),
      errorBorder: _border(ColorsManager.Danger),
      focusedErrorBorder: _border(ColorsManager.Danger, 1.5),
    ),

    // Cards: white, radius 16, 1px Line border
    cardTheme: CardThemeData(
      color: ColorsManager.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: const BorderSide(color: ColorsManager.Line),
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: ColorsManager.Line,
      thickness: 1,
      space: 1,
    ),

    // Filter chips (All / Present / Rejected / Absent)
    chipTheme: ChipThemeData(
      backgroundColor: ColorsManager.white,
      selectedColor: ColorsManager.primaryColor,
      showCheckmark: false,
      side: const BorderSide(color: ColorsManager.Line),
      shape: const StadiumBorder(),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      labelStyle: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.Muted,
      ),
      // used for ChoiceChip when selected
      secondaryLabelStyle: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.white,
      ),
    ),

    // Bottom navigation (Home / History / Profile) with labels
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: ColorsManager.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 70.h,
      indicatorColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 22.r,
          color: selected
              ? ColorsManager.primaryColor
              : ColorsManager.Muted,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11.sp,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected
              ? ColorsManager.primaryColor
              : ColorsManager.Muted,
        );
      }),
    ),

    // In case BottomNavigationBar is used instead of NavigationBar
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor:ColorsManager.white,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: ColorsManager.primaryColor,
      unselectedItemColor: ColorsManager.Muted,
      selectedLabelStyle: TextStyle(
        fontSize: 11.sp,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 11.sp,
        fontWeight: FontWeight.w500,
      ),
    ),

    // Export report sheet: radius 24 on top
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: ColorsManager.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: ColorsManager.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: ColorsManager.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      titleTextStyle: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        color: ColorsManager.Ink,
      ),
      contentTextStyle: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: ColorsManager.Muted,
      ),
    ),

    // Toggles (Detect mock location, Push notifications)
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(ColorsManager.white),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? ColorsManager.primaryColor
            : ColorsManager.switchOff;
      }),
      trackOutlineColor:
      const WidgetStatePropertyAll(Colors.transparent),
    ),

    // Quiz options (radio)
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? ColorsManager.primaryColor
            : ColorsManager.Muted;
      }),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: ColorsManager.primaryColor,
      linearTrackColor: ColorsManager.Line,
      circularTrackColor: ColorsManager.Line,
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: ColorsManager.Ink,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color:ColorsManager.white,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
    ),

    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: ColorsManager.primaryColor,
    ),
  );

  /// Danger button (Button/Danger): End session now, Log out...
  /// Usage: ElevatedButton(style: AppTheme.dangerButton, ...)
  static ButtonStyle get dangerButton => ElevatedButton.styleFrom(
    backgroundColor: ColorsManager.Danger,
    foregroundColor: ColorsManager.white,
    elevation: 0,
    minimumSize: Size(double.infinity, 52.h),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14.r),
    ),
    textStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
  );
}