import 'package:lambda/features/music_player/domain/entities/song_entity.dart';

/// Contract for audio playback operations.
/// Implemented in the data layer by [AudioRepositoryImpl].
abstract class IAudioRepository {
  /// Loads and begins playing the given [song].
  Future<void> playSong(SongEntity song);

  /// Resumes playback of the current song.
  Future<void> play();

  /// Pauses playback of the current song.
  Future<void> pause();

  /// Seeks to the given [position] within the current song.
  Future<void> seek(Duration position);

  /// Stops playback entirely.
  Future<void> stop();

  /// Skips to the next song in the queue.
  Future<void> skipToNext();

  /// Skips to the previous song in the queue.
  Future<void> skipToPrevious();

  /// Skips to a specific item in the queue.
  Future<void> skipToQueueItem(int index);

  /// A stream that emits the current playback position.
  Stream<Duration> get positionStream;
}

