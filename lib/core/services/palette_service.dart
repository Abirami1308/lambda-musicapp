import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';

class AppThemePalette {
  static const Color background = Color(0xFF0A0F14); // Dark Charcoal
  static const Color surface = Color(0xFF141E27);    // Surface Dark
  static const Color secondarySurface = Color(0xFF1F4068); // Deep Blue
  static const Color softHighlight = Color(0xFFEAF6F6); // Light Cyan/White
  static const Color subtleAccent = Color(0xFF00ADB5);  // Teal
  static const Color primaryAccent = Color(0xFF14FFEC);  // Cyan
}

class PaletteService {
  static Future<PaletteInfo> extractPalette(ImageProvider imageProvider) async {
    final palette = await PaletteGenerator.fromImageProvider(
      imageProvider,
      maximumColorCount: 20,
    );

    final primary = palette.dominantColor?.color ?? AppThemePalette.primaryAccent;
    final accent = palette.vibrantColor?.color ?? palette.lightVibrantColor?.color ?? AppThemePalette.subtleAccent;
    final background = palette.darkMutedColor?.color ?? AppThemePalette.background;

    return PaletteInfo(
      primary: primary,
      accent: accent,
      background: background,
      secondary: palette.mutedColor?.color ?? AppThemePalette.secondarySurface,
      surface: AppThemePalette.surface,
      onSurface: AppThemePalette.softHighlight,
    );
  }
}

class PaletteInfo {
  final Color primary;
  final Color accent;
  final Color background;
  final Color secondary;
  final Color surface;
  final Color onSurface;

  PaletteInfo({
    required this.primary,
    required this.accent,
    required this.background,
    required this.secondary,
    required this.surface,
    required this.onSurface,
  });
}

