import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryGreenDark = Color(0xFF0E7255);
  static const Color primaryGreenLight = Color(0xFFD4F2E9);
}

MaterialStateProperty<Color?> createMaterialColor(Color color) {
  return MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
    // Return the same color for all states
    return color;
  });
}
