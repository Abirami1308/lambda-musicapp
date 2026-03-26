import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';
import 'package:lambda/features/playlists/presentation/controllers/playlist_providers.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';
import 'package:lambda/features/music_player/presentation/screens/now_playing_screen.dart';
import 'package:lambda/core/services/palette_service.dart';
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(librarySongsProvider);
    
    return Scaffold(
      backgroundColor: AppThemePalette.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 1. Premium Sticky Header (Spotify influence)
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            stretch: true,
            backgroundColor: AppThemePalette.background.withValues(alpha: 0.8),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              title: const Text(
                "Your Library",
                style: TextStyle(
                  color: Color(0xFFEAF6F6),
                  fontWeight: FontWeight.w900,
                  fontSize: 28,
                  letterSpacing: -1,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppThemePalette.secondarySurface.withValues(alpha: 0.4), AppThemePalette.background],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded, color: Color(0xFFEAF6F6)),
                onPressed: () => ref.read(navigationIndexProvider.notifier).state = 1,
              ),
              IconButton(
                icon: const Icon(Icons.account_circle_outlined, color: Color(0xFFEAF6F6)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Profile coming soon!")),
                  );
                },
              ),
            ],
          ),

          // 2. Filter Chips (YT Music functionality)
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  _buildFilterChip("Playlists", isSelected: true),
                  _buildFilterChip("Artists"),
                  _buildFilterChip("Albums"),
                  _buildFilterChip("Songs"),
                  _buildFilterChip("Downloaded"),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.sort_rounded, color: Color(0xFFEAF6F6).withValues(alpha: 0.5), size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    "Recently Added",
                    style: TextStyle(color: Color(0xFFEAF6F6), fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.grid_view_rounded, color: Color(0xFFEAF6F6).withValues(alpha: 0.5), size: 20),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),

          // 3. Clean Song List (Anti-clutter)
          if (songs.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final song = songs[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppThemePalette.surface.withValues(alpha: 0.2),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppThemePalette.surface,
                        ),
                        child: const Icon(Icons.music_note_rounded, color: AppThemePalette.primaryAccent),
                      ),
                      title: Text(
                        song.title, 
                        style: const TextStyle(color: Color(0xFFEAF6F6), fontWeight: FontWeight.w600, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        song.artist, 
                        style: TextStyle(color: AppThemePalette.softHighlight.withValues(alpha: 0.6), fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.more_vert_rounded, color: Color(0xFFEAF6F6).withValues(alpha: 0.5)),
                        onPressed: () => _showAddToPlaylistBottomSheet(context, ref, song),
                      ),
                      onTap: () {
                        ref.read(queueNotifierProvider.notifier).setQueue(songs, initialIndex: index);
                        ref.read(audioRepositoryProvider).skipToQueueItem(index);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const NowPlayingScreen()),
                        );
                      },
                    ),
                  );
                },
                childCount: songs.length,
              ),
            )
          else
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(60.0),
                  child: Column(
                    children: [
                      Icon(Icons.library_music_rounded, color: Color(0xFFEAF6F6).withValues(alpha: 0.1), size: 100),
                      SizedBox(height: 16),
                      Text(
                        "No local tracks found",
                        style: TextStyle(color: Color(0xFFEAF6F6).withValues(alpha: 0.5), fontSize: 18),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {bool isSelected = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? AppThemePalette.primaryAccent : AppThemePalette.surface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: isSelected ? [
          BoxShadow(
            color: AppThemePalette.primaryAccent.withValues(alpha: 0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ] : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppThemePalette.background : Color(0xFFEAF6F6),
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }


  void _showAddToPlaylistBottomSheet(BuildContext context, WidgetRef ref, SongEntity song) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppThemePalette.surface,
      builder: (context) {
        return Consumer(builder: (context, ref, child) {
          final playlists = ref.watch(playlistsProvider);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("Add to Playlist", style: TextStyle(color: Color(0xFFEAF6F6), fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              if (playlists.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text("No playlists available. Create one first.", style: TextStyle(color: Color(0xFFEAF6F6).withValues(alpha: 0.5))),
                )
              else
                ...playlists.map((playlist) {
                  return ListTile(
                    leading: const Icon(Icons.queue_music_rounded, color: Color(0xFFEAF6F6)),
                    title: Text(playlist.name, style: const TextStyle(color: Color(0xFFEAF6F6))),
                    onTap: () {
                      ref.read(playlistsProvider.notifier).addSongToPlaylist(playlist.id, song.songId);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Added to ${playlist.name}')),
                      );
                    },
                  );
                }),
              const SizedBox(height: 20),
            ],
          );
        });
      },
    );
  }
}

