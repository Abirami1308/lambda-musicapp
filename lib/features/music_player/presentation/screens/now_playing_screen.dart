import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:lambda/core/services/palette_service.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';
import 'package:lambda/features/music_player/presentation/controllers/queue_notifier.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:lambda/features/music_player/presentation/widgets/visualizer_widget.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';
import 'package:lambda/features/music_player/domain/repositories/i_audio_repository.dart';

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> {
  final DraggableScrollableController _queueController = DraggableScrollableController();

  @override
  void dispose() {
    _queueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = ref.watch(currentSongProvider);
    final queueState = ref.watch(queueNotifierProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final audioRepo = ref.watch(audioRepositoryProvider);

    if (currentSong == null) {
      return Scaffold(
        backgroundColor: AppThemePalette.background,
        body: Center(child: Text("No song selected", style: TextStyle(color: AppThemePalette.softHighlight.withValues(alpha: 0.5)))),
      );
    }

    final paletteAsync = ref.watch(paletteProvider);
    final palette = paletteAsync.value ?? PaletteInfo(
      primary: AppThemePalette.primaryAccent, 
      accent: AppThemePalette.subtleAccent, 
      background: AppThemePalette.background,
      secondary: AppThemePalette.secondarySurface,
      surface: AppThemePalette.surface,
      onSurface: AppThemePalette.softHighlight,
    );

    return Scaffold(
      backgroundColor: AppThemePalette.background,
      body: Stack(
        children: [
          // 1. Dynamic Mesh Gradient Background (Vibrant/Premium)
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(seconds: 2),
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
            ),
          ),
          
          // Floating glow blobs for "Mesh" effect
          _buildGlowBlob(palette.primary, Alignment.topRight, 0.3),
          _buildGlowBlob(palette.accent, Alignment.bottomLeft, 0.15),
          
          // Glassmorphic Overlay (No blur)
          Positioned.fill(
            child: Container(color: AppThemePalette.background.withValues(alpha: 0.4)),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double screenHeight = constraints.maxHeight;
                // Dynamically size album art based on available space
                final double artSize = screenHeight < 600 ? 240 : 320;
                
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Column(
                    children: [
                      _buildHeader(context),
                      SizedBox(height: screenHeight * 0.02),
                      _buildAlbumArt(isPlaying, currentSong, palette, artSize),
                      SizedBox(height: screenHeight * 0.04),
                      _buildSongInfo(currentSong),
                      const SizedBox(height: 10),
                      _buildVisualizer(isPlaying, palette),
                      SizedBox(height: screenHeight * 0.04),
                      _buildProgressBar(audioRepo, currentSong),
                      _buildControls(isPlaying, audioRepo, queueState, palette, ref),
                    ],
                  ),
                );
              },
            ),
          ),

          // 2. Swipe-up Queue (YT Music style Fluidity)
          _buildSwipeUpQueue(queueState, palette, ref),
        ],
      ),
    );
  }

  Widget _buildGlowBlob(Color color, Alignment alignment, double opacity) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: opacity),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: opacity),
              blurRadius: 0,
              spreadRadius: 50,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFEAF6F6), size: 32),
            onPressed: () => Navigator.pop(context),
          ),
          Column(
            children: [
              Text(
                "PLAYING FROM LIBRARY",
                style: TextStyle(
                  color: const Color(0xFFEAF6F6).withValues(alpha: 0.5),
                  letterSpacing: 1.5,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "The Vault",
                style: TextStyle(color: Color(0xFFEAF6F6), fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFFEAF6F6), size: 24),
            onSelected: (value) {
              // Handle menu item selection
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Selected: $value')),
              );
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'add_to_playlist',
                child: Text('Add to Playlist'),
              ),
              const PopupMenuItem<String>(
                value: 'go_to_album',
                child: Text('Go to Album'),
              ),
              const PopupMenuItem<String>(
                value: 'share',
                child: Text('Share'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumArt(bool isPlaying, SongEntity currentSong, PaletteInfo palette, double size) {
    return Hero(
      tag: 'album_art',
      child: AnimatedScale(
        scale: isPlaying ? 1.0 : 0.85,
        duration: const Duration(milliseconds: 600),
        curve: Curves.elasticOut,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: palette.primary.withValues(alpha: isPlaying ? 0.3 : 0.1),
                blurRadius: isPlaying ? 20 : 10,
                spreadRadius: isPlaying ? 5 : 2,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: QueryArtworkWidget(
            id: currentSong.songId,
            type: ArtworkType.AUDIO,
            artworkWidth: double.infinity,
            artworkHeight: double.infinity,
            artworkFit: BoxFit.cover,
            nullArtworkWidget: Container(
              color: Color(0xFFEAF6F6).withValues(alpha: 0.1),
              child: const Icon(Icons.music_note_rounded, color: Color(0xFFEAF6F6), size: 120),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSongInfo(SongEntity currentSong) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          Text(
            currentSong.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFEAF6F6),
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            currentSong.artist,
            style: TextStyle(
              color: Color(0xFFEAF6F6).withValues(alpha: 0.6),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualizer(bool isPlaying, PaletteInfo palette) {
    return SizedBox(
      height: 40,
      child: VisualizerWidget(isPlaying: isPlaying, color: palette.accent),
    );
  }

  Widget _buildProgressBar(IAudioRepository audioRepo, SongEntity currentSong) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: StreamBuilder<Duration>(
        stream: audioRepo.positionStream,
        builder: (context, snapshot) {
          final position = snapshot.data ?? Duration.zero;
          return ProgressBar(
            progress: position,
            total: Duration(milliseconds: currentSong.duration),
            bufferedBarColor: AppThemePalette.softHighlight.withValues(alpha: 0.2),
            baseBarColor: AppThemePalette.softHighlight.withValues(alpha: 0.1),
            progressBarColor: AppThemePalette.primaryAccent,
            thumbColor: AppThemePalette.primaryAccent,
            barHeight: 4,
            thumbRadius: 6,
            onSeek: (duration) => audioRepo.seek(duration),
          );
        }
      ),
    );
  }

  Widget _buildControls(bool isPlaying, IAudioRepository audioRepo, QueueState queueState, PaletteInfo palette, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: Icon(
              Icons.shuffle_rounded, 
              color: queueState.shuffleEnabled ? palette.accent : Colors.white38,
            ),
            onPressed: () => ref.read(queueNotifierProvider.notifier).toggleShuffle(),
          ),
          IconButton(
            icon: const Icon(Icons.skip_previous_rounded, color: Color(0xFFEAF6F6), size: 48),
            onPressed: () => audioRepo.skipToPrevious(),
          ),
          GestureDetector(
            onTap: () => isPlaying ? audioRepo.pause() : audioRepo.play(),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppThemePalette.primaryAccent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppThemePalette.primaryAccent.withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: AppThemePalette.background,
                size: 50,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.skip_next_rounded, color: Color(0xFFEAF6F6), size: 48),
            onPressed: () => audioRepo.skipToNext(),
          ),
          IconButton(
            icon: Icon(
              queueState.repeatMode == RepeatMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded, 
              color: queueState.repeatMode != RepeatMode.off ? palette.accent : Colors.white38,
            ),
            onPressed: () => ref.read(queueNotifierProvider.notifier).toggleRepeat(),
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeUpQueue(QueueState queueState, PaletteInfo palette, WidgetRef ref) {
    return DraggableScrollableSheet(
      controller: _queueController,
      initialChildSize: 0.15,
      minChildSize: 0.15,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppThemePalette.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            children: [
                const SizedBox(height: 8),
                Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppThemePalette.softHighlight.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    if (_queueController.size < 0.2) {
                      _queueController.animateTo(
                        0.9,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                      );
                    } else {
                      _queueController.animateTo(
                        0.15,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      children: [
                        const Text(
                          "Up Next",
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Text(
                          "${queueState.queue.length} Songs",
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ReorderableListView.builder(
                    scrollController: scrollController,
                    onReorder: (oldIndex, newIndex) {
                      // Adjust indices to account for the filter (starting from current)
                      final actualOld = queueState.currentIndex + oldIndex;
                      final actualNew = queueState.currentIndex + newIndex;
                      ref.read(queueNotifierProvider.notifier).reorder(actualOld, actualNew);
                    },
                    itemCount: queueState.queue.length - queueState.currentIndex,
                    itemBuilder: (context, index) {
                      final actualIndex = queueState.currentIndex + index;
                      final song = queueState.queue[actualIndex];
                      final isCurrent = actualIndex == queueState.currentIndex;
                      return ListTile(
                        key: ValueKey(song.songId),
                        onTap: () {
                          ref.read(audioRepositoryProvider).skipToQueueItem(actualIndex);
                        },
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: QueryArtworkWidget(
                            id: song.songId,
                            type: ArtworkType.AUDIO,
                            artworkWidth: 48,
                            artworkHeight: 48,
                            nullArtworkWidget: Container(
                              width: 48, height: 48, 
                              color: Colors.white10,
                              child: const Icon(Icons.music_note, color: Colors.white24),
                            ),
                          ),
                        ),
                        title: Text(
                          song.title,
                          style: TextStyle(
                            color: isCurrent ? palette.accent : Colors.white,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(song.artist, style: const TextStyle(color: Colors.white54)),
                        trailing: const Icon(Icons.drag_handle_rounded, color: Colors.white24),
                      );
                    },
                  ),
                ),
              ],
            ),
        );
      },
    );
  }
}

