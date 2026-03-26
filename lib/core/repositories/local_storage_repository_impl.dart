import 'package:lambda/core/services/hive_service.dart';
import 'package:lambda/core/services/music_scanner_service.dart';
import 'package:lambda/features/music_player/data/models/song_model.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';
import 'package:lambda/core/repositories/i_local_storage_repository.dart';

/// Concrete implementation of [ILocalStorageRepository].
/// Bridges Hive persistence and device scanning to domain entities.
class LocalStorageRepositoryImpl implements ILocalStorageRepository {
  final HiveService _hiveService;
  final MusicScannerService _scannerService;

  LocalStorageRepositoryImpl(this._hiveService, this._scannerService);

  @override
  List<SongEntity> getCachedSongs() {
    return _hiveService
        .getAllSongs()
        .map((model) => model.toEntity())
        .toList();
  }

  @override
  Future<void> saveSongs(List<SongEntity> songs) async {
    final models =
        songs.map((entity) => SongModel.fromEntity(entity)).toList();
    await _hiveService.saveSongs(models);
  }

  @override
  Future<List<SongEntity>> scanAndCacheSongs() async {
    final models = await _scannerService.scanLocalSongs();
    if (models.isNotEmpty) {
      await _hiveService.saveSongs(models);
    }
    return models.map((model) => model.toEntity()).toList();
  }
}

