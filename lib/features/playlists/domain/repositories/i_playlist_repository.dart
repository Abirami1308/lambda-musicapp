import 'package:lambda/features/playlists/domain/entities/playlist_entity.dart';

abstract class IPlaylistRepository {
  List<PlaylistEntity> getAllPlaylists();
  Future<void> createPlaylist(String name);
  Future<void> updatePlaylist(PlaylistEntity playlist);
  Future<void> deletePlaylist(String id);
  Future<void> addSongToPlaylist(String playlistId, int songId);
  Future<void> removeSongFromPlaylist(String playlistId, int songId);
}

