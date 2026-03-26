import 'package:lambda/core/services/hive_service.dart';
import 'package:lambda/features/playlists/domain/entities/playlist_entity.dart';
import 'package:lambda/features/playlists/domain/repositories/i_playlist_repository.dart';

class PlaylistRepositoryImpl implements IPlaylistRepository {
  final HiveService _hiveService;

  PlaylistRepositoryImpl(this._hiveService);

  @override
  List<PlaylistEntity> getAllPlaylists() {
    return _hiveService.playlistsBox.values.toList();
  }

  @override
  Future<void> createPlaylist(String name) async {
    final newPlaylist = PlaylistEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      songIds: [],
    );
    await _hiveService.playlistsBox.put(newPlaylist.id, newPlaylist);
  }

  @override
  Future<void> updatePlaylist(PlaylistEntity playlist) async {
    await _hiveService.playlistsBox.put(playlist.id, playlist);
  }

  @override
  Future<void> deletePlaylist(String id) async {
    await _hiveService.playlistsBox.delete(id);
  }

  @override
  Future<void> addSongToPlaylist(String playlistId, int songId) async {
    final box = _hiveService.playlistsBox;
    final playlist = box.get(playlistId);
    if (playlist != null) {
      if (!playlist.songIds.contains(songId)) {
        final updatedIds = List<int>.from(playlist.songIds)..add(songId);
        final updatedPlaylist = playlist.copyWith(songIds: updatedIds);
        await box.put(playlistId, updatedPlaylist);
      }
    }
  }

  @override
  Future<void> removeSongFromPlaylist(String playlistId, int songId) async {
    final box = _hiveService.playlistsBox;
    final playlist = box.get(playlistId);
    if (playlist != null) {
      if (playlist.songIds.contains(songId)) {
        final updatedIds = List<int>.from(playlist.songIds)..remove(songId);
        final updatedPlaylist = playlist.copyWith(songIds: updatedIds);
        await box.put(playlistId, updatedPlaylist);
      }
    }
  }
}

