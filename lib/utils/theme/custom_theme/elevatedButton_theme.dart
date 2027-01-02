import 'package:flutter/material.dart';
import '../../constants/design_tokens.dart';

class FElevatedButtonTheme {
  FElevatedButtonTheme._();

  // Light theme buttons
  static final lightElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: DesignTokens.gold,
      foregroundColor: DesignTokens.forest,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      elevation: 0,
    ),
  );

  // Dark theme buttons
  static final darkElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: DesignTokens.gold,
      foregroundColor: DesignTokens.forest,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      elevation: 0,
    ),
  );
}
