import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lambda/core/services/hive_service.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';
import 'package:lambda/features/home/presentation/screens/home_screen.dart';
import 'package:lambda/features/music_player/presentation/widgets/mini_player.dart';
import 'package:lambda/features/search/presentation/screens/search_screen.dart';
import 'package:lambda/features/music_player/presentation/screens/library_screen.dart';
import 'package:lambda/features/playlists/presentation/screens/playlists_screen.dart';
import 'package:lambda/core/services/audio_engine_service.dart';
import 'package:lambda/core/widgets/dynamic_background.dart';
import 'package:lambda/core/services/palette_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('LAMBDA: WidgetsFlutterBinding initialized');
  
  try {
    // Initialize Persistence
    final hiveService = HiveService();
    debugPrint('LAMBDA: Starting HiveService init...');
    await hiveService.init();
    debugPrint('LAMBDA: HiveService init completed');

    // Initialize Audio Service
    debugPrint('LAMBDA: Starting AudioService init...');
    final audioHandler = await initAudioService();
    debugPrint('LAMBDA: AudioService init completed');

    final container = ProviderContainer(
      overrides: [
        hiveServiceProvider.overrideWithValue(hiveService),
        audioHandlerProvider.overrideWithValue(audioHandler),
      ],
    );

    if (audioHandler is LambdaAudioHandler) {
      setupAudioHandlerListeners(container, audioHandler);
    }

    debugPrint('LAMBDA: Calling runApp now');
    runApp(UncontrolledProviderScope(
      container: container,
      child: const LambdaApp(),
    ));
  } catch (e, stacktrace) {
    debugPrint('LAMBDA CRITICAL ERROR: $e\n$stacktrace');
    runApp(MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.red[900],
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Startup Error:\n$e\n\n$stacktrace',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    ));
  }
}


class LambdaApp extends StatelessWidget {
  const LambdaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lambda',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppThemePalette.background,
        colorScheme: const ColorScheme.dark(
          primary: AppThemePalette.primaryAccent,
          surface: AppThemePalette.surface,
          onSurface: Color(0xFFEAF6F6),
          secondary: AppThemePalette.secondarySurface,
          tertiary: AppThemePalette.subtleAccent,
          surfaceContainer: AppThemePalette.secondarySurface,
        ),
        dividerColor: AppThemePalette.softHighlight.withValues(alpha: 0.1),
        textTheme: GoogleFonts.outfitTextTheme(
          ThemeData.dark().textTheme.copyWith(
            bodyLarge: const TextStyle(color: Color(0xFFEAF6F6)),
            bodyMedium: const TextStyle(color: Color(0xFFEAF6F6)),
            labelMedium: const TextStyle(color: Color(0xFFEAF6F6)),
          ),
        ),
        useMaterial3: true,
      ),
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends ConsumerWidget {
  const MainScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(navigationIndexProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DynamicBackground(
        child: Stack(
          children: [
            IndexedStack(
              index: index,
              children: const [
                HomeScreen(),
                SearchScreen(),
                LibraryScreen(),
                PlaylistsScreen(),
              ],
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: MiniPlayer(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppThemePalette.background.withValues(alpha: 0.95),
          border: Border(top: BorderSide(color: AppThemePalette.softHighlight.withValues(alpha: 0.15))),
        ),
        child: BottomNavigationBar(
          currentIndex: index,
          onTap: (val) => ref.read(navigationIndexProvider.notifier).state = val,
          backgroundColor: Colors.transparent,
          selectedItemColor: AppThemePalette.primaryAccent,
          unselectedItemColor: AppThemePalette.softHighlight.withValues(alpha: 0.5),
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: "Search"),
            BottomNavigationBarItem(icon: Icon(Icons.library_music_rounded), label: "Library"),
            BottomNavigationBarItem(icon: Icon(Icons.queue_music_rounded), label: "Playlists"),
          ],
        ),
      ),
    );
  }
}

