import 'package:audio_service/audio_service.dart';
import 'package:lambda/core/services/audio_engine_service.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';
import 'package:lambda/features/music_player/domain/repositories/i_audio_repository.dart';

/// Concrete implementation of [IAudioRepository].
/// Delegates all playback operations to [AudioHandler].
class AudioRepositoryImpl implements IAudioRepository {
  final AudioHandler _audioHandler;

  AudioRepositoryImpl(this._audioHandler);

  @override
  Future<void> playSong(SongEntity song) async {
    final mediaItem = MediaItem(
      id: song.path,
      album: song.album,
      title: song.title,
      artist: song.artist,
      duration: Duration(milliseconds: song.duration),
    );
    if (_audioHandler is LambdaAudioHandler) {
      await _audioHandler.playSong(song.path, mediaItem);
    } else {
        await _audioHandler.playMediaItem(mediaItem);
    }
  }

  @override
  Future<void> play() => _audioHandler.play();

  @override
  Future<void> pause() => _audioHandler.pause();

  @override
  Future<void> seek(Duration position) => _audioHandler.seek(position);

  @override
  Future<void> stop() => _audioHandler.stop();

  @override
  Future<void> skipToNext() => _audioHandler.skipToNext();

  @override
  Future<void> skipToPrevious() => _audioHandler.skipToPrevious();

  @override
  Future<void> skipToQueueItem(int index) => _audioHandler.skipToQueueItem(index);

  @override
  Stream<Duration> get positionStream {
      if (_audioHandler is LambdaAudioHandler) {
          return _audioHandler.positionStream;
      }
      return Stream.value(Duration.zero);
  }
}

