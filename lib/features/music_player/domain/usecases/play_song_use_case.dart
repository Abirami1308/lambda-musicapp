import 'package:lambda/features/music_player/domain/entities/song_entity.dart';
import 'package:lambda/features/music_player/domain/repositories/i_audio_repository.dart';

/// Initiates playback of a specific song.
class PlaySongUseCase {
  final IAudioRepository _repository;

  PlaySongUseCase(this._repository);

  /// Loads and plays the given [song].
  Future<void> call(SongEntity song) {
    return _repository.playSong(song);
  }
}

