import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';

class LambdaAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  AudioPlayer get player => _player;
  Stream<Duration> get positionStream => _player.positionStream;

  List<SongEntity> _queue = [];
  int _currentIndex = -1;
  int _repeatMode = 0; // 0=off, 1=all, 2=one

  // Callback to inform presentation that the queue index changed
  void Function(int)? onIndexChanged;

  LambdaAudioHandler() {
    // Broadcast playback state changes
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    
    // Handle end of song
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        skipToNext();
      }
    });
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() => _player.stop();

  void updateQueueState(List<SongEntity> queueList, int index, bool shuffle, int repeatMode) {
    _queue = queueList;
    _currentIndex = index;
    _repeatMode = repeatMode;
    
    // Broadcast the updated queue to the OS
    final mediaItems = _queue.map((song) => MediaItem(
      id: song.id,
      title: song.title,
      artist: song.artist,
      duration: Duration(milliseconds: song.duration),
    )).toList();
    
    queue.add(mediaItems);
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= _queue.length) return;
    await _playIndex(index);
  }

  @override
  Future<void> skipToNext() async {
    if (_queue.isEmpty) return;
    if (_repeatMode == 2) { // Repeat one
      _playIndex(_currentIndex);
      return;
    }

    int nextIndex = _currentIndex + 1;
    if (nextIndex >= _queue.length) {
      nextIndex = _repeatMode == 1 ? 0 : _queue.length - 1;
    }
    _playIndex(nextIndex);
  }

  @override
  Future<void> skipToPrevious() async {
    if (_queue.isEmpty) return;
    if (_repeatMode == 2) { // Repeat one
      _playIndex(_currentIndex);
      return;
    }

    int prevIndex = _currentIndex - 1;
    if (prevIndex < 0) {
      prevIndex = _repeatMode == 1 ? _queue.length - 1 : 0;
    }
    _playIndex(prevIndex);
  }

  Future<void> _playIndex(int index) async {
    if (index >= 0 && index < _queue.length) {
      _currentIndex = index;
      if (onIndexChanged != null) onIndexChanged!(index);
      
      final song = _queue[index];
      final item = MediaItem(
        id: song.id,
        title: song.title,
        artist: song.artist,
        duration: Duration(milliseconds: song.duration),
      );
      await playSong(song.path, item);
    }
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _currentIndex,
    );
  }

  Future<void> playSong(String path, MediaItem item) async {
    mediaItem.add(item);
    await _player.setAudioSource(AudioSource.file(path));
    play();
  }
}

