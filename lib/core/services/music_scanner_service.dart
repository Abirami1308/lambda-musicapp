import 'package:on_audio_query/on_audio_query.dart' hide SongModel;
import 'package:permission_handler/permission_handler.dart';
import 'package:lambda/features/music_player/data/models/song_model.dart';

class MusicScannerService {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  Future<bool> requestPermissions() async {
    bool hasPermission = false;
    
    // Request for Android 13+
    final audioStatus = await Permission.audio.request();
    if (audioStatus.isGranted) {
      hasPermission = true;
    } else {
      // Fallback for older Android versions
      final storageStatus = await Permission.storage.request();
      if (storageStatus.isGranted) {
        hasPermission = true;
      }
    }
    
    return hasPermission;
  }

  Future<List<SongModel>> scanLocalSongs() async {
    List<SongModel> songs = [];
    final hasPermission = await requestPermissions();
    
    if (hasPermission) {
      final querySongs = await _audioQuery.querySongs(
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      for (var song in querySongs) {
        if (song.isMusic == true) {
          songs.add(
            SongModel(
              songId: song.id,
              title: song.title,
              artist: song.artist ?? "Unknown Artist",
              album: song.album ?? "Unknown Album",
              path: song.data,
              duration: song.duration ?? 0,
            ),
          );
        }
      }
    }
    return songs;
  }
}

