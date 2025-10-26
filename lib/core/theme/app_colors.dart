import 'package:flutter/material.dart';

/// Centralized app color palette for consistent usage across the app.
/// Notes: Use const where possible; Material grey shades use getters to match existing visuals.
class AppColors {
  // Brand
  static const Color brandGreen = Color(0xFF3E8F68);

  // Neutrals & utility
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color white24 = Colors.white24;
  static const Color black87 = Colors.black87;

  // Shadows
  static const Color shadowBlack08 = Color(0x14000000);
  static const Color shadowBlack04 = Color(0x0A000000);

  // Fills & borders
  static const Color fillLightGray = Color(0xFFF7F7F7);
  static const Color borderLightGray = Color(0xFFF1F1F1);
  static const Color accent = Color(0xFFFDBE44);
  static const Color screenBody = Color(0xFFFAFAFA);
  static const Color achievementBgColor = Color(0xFFFFF7E9);
  static const Color dealsBgColor = Color(0xFF3E8F68);
  static const Color pointsHistoryTabBgColor = Color(0xFFF9FAFB);


  // Material grey shades mapped for consistency
  static Color get grey600 => Colors.grey.shade600;
  static Color get grey300 => Colors.grey.shade300;

  // Gray text
  static const Color greyText = Color(0xFF8B8B8B);
  static const Color greyTextTwo = Color(0xFF666666);
  static const Color inputHintText = Color(0xFFB0B0B0);

  // Dark text
  static const Color darkText = Color(0xFF1D1D1D);
  static const Color blackText = Color(0xFF2D2D2D);

  // Buttons
  static const Color buttonGray = Color(0xFFD3D3D3);
}
