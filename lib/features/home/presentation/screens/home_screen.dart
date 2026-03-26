import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';
import 'package:lambda/features/music_player/presentation/screens/now_playing_screen.dart';
import 'package:lambda/core/theme/glow_styles.dart';
import 'package:lambda/core/services/palette_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(librarySongsProvider);

    return CustomScrollView(

      slivers: [
        SliverAppBar(
          expandedHeight: 120,
          floating: true,
          backgroundColor: AppThemePalette.background,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            centerTitle: false,
            title: Text(
              "Local Discovery",
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: "Scan Library",
              onPressed: () => ref.read(librarySongsProvider.notifier).scanSongs(),
            ),
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: () => ref.read(navigationIndexProvider.notifier).state = 1,
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Settings coming soon!")),
                );
              },
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(context, "Recently Played"),
              _buildHorizontalList(context, ref, songs),
              _buildSectionHeader(context, "Suggested Mix"),
              _buildHorizontalList(context, ref, songs),
              _buildSectionHeader(context, "Most Played"),
              _buildHorizontalList(context, ref, songs),
              const SizedBox(height: 100), // Space for mini player
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildHorizontalList(BuildContext context, WidgetRef ref, List<SongEntity> songs) {
    if (songs.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text("No songs found. Scan your library.", style: TextStyle(color: Color(0xFFEAF6F6).withValues(alpha: 0.2))),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          return GestureDetector(
            onTap: () {
              ref.read(queueNotifierProvider.notifier).setQueue(songs, initialIndex: index);
              ref.read(audioRepositoryProvider).skipToQueueItem(index);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NowPlayingScreen()),
              );
            },
            child: Container(
              width: 150,
              margin: const EdgeInsets.only(right: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: AppThemePalette.secondarySurface,
                      boxShadow: [
                        BoxShadow(
                          color: AppThemePalette.primaryAccent.withValues(alpha: 0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: QueryArtworkWidget(
                      id: song.songId,
                      type: ArtworkType.AUDIO,
                      artworkFit: BoxFit.cover,
                      artworkBorder: BorderRadius.circular(15),
                      nullArtworkWidget: Center(
                        child: Icon(Icons.music_note, color: Color(0xFFEAF6F6).withValues(alpha: 0.1), size: 60),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFEAF6F6), fontWeight: FontWeight.w500),
                  ),
                  Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5), fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

