import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const primary2 = Color(0xFF06B6D4);
  static const danger = Color(0xFFEF4444);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);

  static LinearGradient brandGradient([double opacity = 1]) => LinearGradient(
        colors: [
          primary.withOpacity(opacity),
          primary2.withOpacity(opacity),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}
