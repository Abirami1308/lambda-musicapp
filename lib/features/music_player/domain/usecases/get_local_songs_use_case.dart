import 'package:lambda/features/music_player/domain/entities/song_entity.dart';
import 'package:lambda/core/repositories/i_local_storage_repository.dart';

/// Retrieves the user's local song library.
class GetLocalSongsUseCase {
  final ILocalStorageRepository _repository;

  GetLocalSongsUseCase(this._repository);

  /// Returns the cached song list from local storage.
  List<SongEntity> call() {
    return _repository.getCachedSongs();
  }

  /// Triggers a device scan, caches results, and returns the updated list.
  Future<List<SongEntity>> scanAndCache() {
    return _repository.scanAndCacheSongs();
  }
}

