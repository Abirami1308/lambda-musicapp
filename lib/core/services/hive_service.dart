import 'package:hive_flutter/hive_flutter.dart';
import 'package:lambda/features/music_player/data/models/song_model.dart';
import 'package:lambda/features/playlists/domain/entities/playlist_entity.dart';
class HiveService {
  static const String songsBoxName = 'songs_box';
  static const String playlistsBoxName = 'playlists_box';
  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(SongModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(PlaylistEntityAdapter());
    }
    await Hive.openBox<SongModel>(songsBoxName);
    await Hive.openBox<PlaylistEntity>(playlistsBoxName);
  }
  Box<SongModel> get songsBox => Hive.box<SongModel>(songsBoxName);
  Box<PlaylistEntity> get playlistsBox => Hive.box<PlaylistEntity>(playlistsBoxName);
  Future<void> saveSongs(List<SongModel> songs) async {
    final box = songsBox;
    await box.clear();
    await box.addAll(songs);
  }
  List<SongModel> getAllSongs() {
    return songsBox.values.toList();
  }
}
