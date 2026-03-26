import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';
import 'package:lambda/core/services/palette_service.dart';
import 'package:lambda/features/music_player/presentation/screens/now_playing_screen.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);

    if (currentSong == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NowPlayingScreen()),
        );
      },
      child: Container(
        height: 70,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppThemePalette.secondarySurface,
          border: Border.all(color: AppThemePalette.softHighlight.withValues(alpha: 0.1)),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: AppThemePalette.primaryAccent.withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            Hero(
              tag: 'album_art',
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppThemePalette.background,
                ),
                clipBehavior: Clip.antiAlias,
                child: QueryArtworkWidget(
                  id: currentSong.songId,
                  type: ArtworkType.AUDIO,
                  artworkFit: BoxFit.cover,
                  nullArtworkWidget: const Icon(Icons.music_note, color: Colors.white24),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentSong.title,
                    style: TextStyle(
                      color: const Color(0xFFEAF6F6),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    currentSong.artist,
                    style: TextStyle(
                      color: const Color(0xFFEAF6F6).withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: AppThemePalette.primaryAccent,
                size: 30,
              ),
              onPressed: () {
                if (isPlaying) {
                  ref.read(audioRepositoryProvider).pause();
                } else {
                  ref.read(audioRepositoryProvider).play();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.skip_next_rounded, color: Color(0xFFEAF6F6), size: 30),
              onPressed: () => ref.read(audioRepositoryProvider).skipToNext(),
            ),
          ],
        ),
      ),
    );
  }
}
