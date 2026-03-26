import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lambda/features/playlists/presentation/controllers/playlist_providers.dart';
import 'package:lambda/features/playlists/presentation/screens/playlist_detail_screen.dart';
import 'package:lambda/core/services/palette_service.dart';

class PlaylistsScreen extends ConsumerWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Playlists'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreatePlaylistDialog(context, ref),
          )
        ],
      ),
      body: playlists.isEmpty
          ? Center(
              child: Text(
                'No playlists yet.\nTap + to create one.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppThemePalette.softHighlight.withValues(alpha: 0.5), fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 150),
              itemCount: playlists.length,
              itemBuilder: (context, index) {
                final playlist = playlists[index];
                return ListTile(
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppThemePalette.surface.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.queue_music_rounded, color: AppThemePalette.softHighlight),
                  ),
                  title: Text(playlist.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${playlist.songIds.length} songs', style: const TextStyle(color: AppThemePalette.softHighlight)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => ref.read(playlistsProvider.notifier).deletePlaylist(playlist.id),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlaylistDetailScreen(playlist: playlist),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Future<void> _showCreatePlaylistDialog(BuildContext context, WidgetRef ref) async {
    String playlistName = '';
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppThemePalette.surface,
          title: const Text('New Playlist', style: TextStyle(color: Color(0xFFEAF6F6))),
          content: TextField(
            autofocus: true,
            style: const TextStyle(color: Color(0xFFEAF6F6)),
            decoration: InputDecoration(
              hintText: 'Playlist Name',
              hintStyle: TextStyle(color: const Color(0xFFEAF6F6).withValues(alpha: 0.5)),
            ),
            onChanged: (value) => playlistName = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: const Color(0xFFEAF6F6).withValues(alpha: 0.5))),
            ),
            TextButton(
              onPressed: () {
                if (playlistName.trim().isNotEmpty) {
                  ref.read(playlistsProvider.notifier).createPlaylist(playlistName.trim());
                  Navigator.pop(context);
                }
              },
              child: const Text('Create', style: TextStyle(color: AppThemePalette.primaryAccent)),
            ),
          ],
        );
      },
    );
  }
}

