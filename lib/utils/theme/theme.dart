import 'package:flutter/material.dart';
import '../constants/design_tokens.dart';
import 'custom_theme/elevatedButton_theme.dart';
import 'custom_theme/text_theme.dart';
import 'custom_theme/appbar_theme.dart';
import 'custom_theme/bottomsheet_theme.dart';

class FAppTheme {
  FAppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: DesignTokens.fontFamily,
    brightness: Brightness.light,
    primaryColor: DesignTokens.forest,
    colorScheme: ColorScheme.fromSeed(
      seedColor: DesignTokens.forest,
      primary: DesignTokens.forest,
      secondary: DesignTokens.gold,
      surface: DesignTokens.card,
    ),
    scaffoldBackgroundColor: DesignTokens.background,
    appBarTheme: FAppBarTheme.lightAppBarTheme,
    bottomSheetTheme: FBottomSheetTheme.lightBottomSheetTheme,
    textTheme: FTextTheme.lightTextTheme,
    elevatedButtonTheme: FElevatedButtonTheme.lightElevatedButtonTheme,
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: DesignTokens.fontFamily,
    brightness: Brightness.dark,
    primaryColor: DesignTokens.forest,
    colorScheme: ColorScheme.fromSeed(
      seedColor: DesignTokens.forest,
      brightness: Brightness.dark,
      primary: DesignTokens.forest,
      secondary: DesignTokens.gold,
      surface: DesignTokens.scannerBackground,
    ),
    scaffoldBackgroundColor: DesignTokens.scannerBackground,
    appBarTheme: FAppBarTheme.darkAppBarTheme,
    bottomSheetTheme: FBottomSheetTheme.darkBottomSheetTheme,
    textTheme: FTextTheme.darkTextTheme,
    elevatedButtonTheme: FElevatedButtonTheme.darkElevatedButtonTheme,
  );
}
