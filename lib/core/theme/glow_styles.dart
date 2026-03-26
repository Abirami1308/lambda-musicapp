import 'package:flutter/material.dart';
import 'package:lambda/core/services/palette_service.dart';

class GlowStyles {
  static List<BoxShadow> getGlow(Color color, {double blurRadius = 15, double spreadRadius = 1}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.5),
        blurRadius: blurRadius,
        spreadRadius: spreadRadius,
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.2),
        blurRadius: blurRadius * 2,
        spreadRadius: spreadRadius * 0.5,
      ),
    ];
  }

  static LinearGradient get cyanTealGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppThemePalette.primaryAccent,
      AppThemePalette.subtleAccent,
    ],
  );

  static BoxDecoration get cardDecoration => BoxDecoration(
    borderRadius: BorderRadius.circular(15),
    color: AppThemePalette.secondarySurface,
    boxShadow: getGlow(AppThemePalette.primaryAccent.withValues(alpha: 0.1), blurRadius: 10),
  );
}

