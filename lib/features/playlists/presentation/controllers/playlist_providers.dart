import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lambda/features/playlists/data/repositories/playlist_repository_impl.dart';
import 'package:lambda/features/playlists/domain/entities/playlist_entity.dart';
import 'package:lambda/features/playlists/domain/repositories/i_playlist_repository.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';

// ── Repository Provider ──────────────────────────────────────────────────────

final playlistRepositoryProvider = Provider<IPlaylistRepository>((ref) {
  return PlaylistRepositoryImpl(ref.watch(hiveServiceProvider));
});

// ── Playlists State ──────────────────────────────────────────────────────────

final playlistsProvider = StateNotifierProvider<PlaylistsNotifier, List<PlaylistEntity>>((ref) {
  return PlaylistsNotifier(ref.watch(playlistRepositoryProvider));
});

class PlaylistsNotifier extends StateNotifier<List<PlaylistEntity>> {
  final IPlaylistRepository _repository;

  PlaylistsNotifier(this._repository) : super([]) {
    _loadPlaylists();
  }

  void _loadPlaylists() {
    state = _repository.getAllPlaylists();
  }

  Future<void> createPlaylist(String name) async {
    await _repository.createPlaylist(name);
    _loadPlaylists();
  }

  Future<void> deletePlaylist(String id) async {
    await _repository.deletePlaylist(id);
    _loadPlaylists();
  }

  Future<void> addSongToPlaylist(String playlistId, int songId) async {
    await _repository.addSongToPlaylist(playlistId, songId);
    _loadPlaylists();
  }

  Future<void> removeSongFromPlaylist(String playlistId, int songId) async {
    await _repository.removeSongFromPlaylist(playlistId, songId);
    _loadPlaylists();
  }
}

