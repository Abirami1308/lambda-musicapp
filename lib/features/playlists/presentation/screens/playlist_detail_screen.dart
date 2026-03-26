import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lambda/features/playlists/domain/entities/playlist_entity.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';
import 'package:lambda/features/playlists/presentation/controllers/playlist_providers.dart';
import 'package:lambda/core/widgets/dynamic_background.dart';
import 'package:lambda/core/services/palette_service.dart';
import 'package:on_audio_query/on_audio_query.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  final PlaylistEntity playlist;

  const PlaylistDetailScreen({super.key, required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch playlists continuously to get updates if a song is removed
    final playlists = ref.watch(playlistsProvider);
    final currentPlaylist = playlists.firstWhere(
      (p) => p.id == playlist.id,
      orElse: () => playlist,
    );

    final allSongs = ref.watch(librarySongsProvider);
    final playlistSongs = allSongs.where((song) => currentPlaylist.songIds.contains(song.songId)).toList();

    return Scaffold(
      backgroundColor: AppThemePalette.background,
      body: DynamicBackground(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(currentPlaylist.name),
                background: Container(
                  color: AppThemePalette.background.withValues(alpha: 0.5),
                  child: const Center(
                    child: Icon(Icons.library_music_rounded, size: 80, color: AppThemePalette.softHighlight),
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (playlistSongs.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                      child: Text("Playlist is empty", style: TextStyle(color: AppThemePalette.softHighlight.withValues(alpha: 0.5))),
                      ),
                    );
                  }
                  final song = playlistSongs[index];
                  return ListTile(
                    leading: QueryArtworkWidget(
                      id: song.songId,
                      type: ArtworkType.AUDIO,
                      nullArtworkWidget: const Icon(Icons.music_note, color: AppThemePalette.softHighlight),
                    ),
                    title: Text(song.title, maxLines: 1),
                    subtitle: Text(song.artist, style: const TextStyle(color: AppThemePalette.softHighlight)),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                      onPressed: () {
                        ref.read(playlistsProvider.notifier).removeSongFromPlaylist(currentPlaylist.id, song.songId);
                      },
                    ),
                    onTap: () {
                      ref.read(queueNotifierProvider.notifier).setQueue(playlistSongs, initialIndex: index);
                      ref.read(audioRepositoryProvider).skipToQueueItem(index);
                    },
                  );
                },
                childCount: playlistSongs.isEmpty ? 1 : playlistSongs.length,
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 150)),
          ],
        ),
      ),
    );
  }
}

