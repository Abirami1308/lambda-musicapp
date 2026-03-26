import 'package:lambda/features/music_player/domain/entities/song_entity.dart';

/// Contract for local song storage and device scanning.
/// Implemented in the data layer by [LocalStorageRepositoryImpl].
abstract class ILocalStorageRepository {
  /// Returns all songs currently cached in local storage.
  List<SongEntity> getCachedSongs();

  /// Persists the given list of [songs] to local storage.
  Future<void> saveSongs(List<SongEntity> songs);

  /// Scans the device for audio files, caches them, and returns the result.
  Future<List<SongEntity>> scanAndCacheSongs();
}

