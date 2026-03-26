import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';
import 'package:lambda/core/services/palette_service.dart';

class DynamicBackground extends ConsumerWidget {
  final Widget child;

  const DynamicBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paletteAsync = ref.watch(paletteProvider);
    final palette = paletteAsync.value ?? PaletteInfo(
      primary: AppThemePalette.primaryAccent, 
      accent: AppThemePalette.subtleAccent, 
      background: AppThemePalette.background,
      secondary: AppThemePalette.secondarySurface,
      surface: AppThemePalette.surface,
      onSurface: AppThemePalette.softHighlight,
    );

    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.primary.withValues(alpha: 0.3),
            AppThemePalette.background,
            palette.accent.withValues(alpha: 0.2),
          ],
        ),
      ),
      child: child,
    );
  }
}

