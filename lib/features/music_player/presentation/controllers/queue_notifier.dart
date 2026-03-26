import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';

enum RepeatMode { off, all, one }

class QueueState {
  final List<SongEntity> queue;
  final List<SongEntity> originalQueue; // To restore after shuffle off
  final int currentIndex;
  final bool shuffleEnabled;
  final RepeatMode repeatMode;

  QueueState({
    required this.queue,
    required this.originalQueue,
    required this.currentIndex,
    required this.shuffleEnabled,
    required this.repeatMode,
  });

  QueueState copyWith({
    List<SongEntity>? queue,
    List<SongEntity>? originalQueue,
    int? currentIndex,
    bool? shuffleEnabled,
    RepeatMode? repeatMode,
  }) {
    return QueueState(
      queue: queue ?? this.queue,
      originalQueue: originalQueue ?? this.originalQueue,
      currentIndex: currentIndex ?? this.currentIndex,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      repeatMode: repeatMode ?? this.repeatMode,
    );
  }

  SongEntity? get currentSong {
    if (queue.isEmpty || currentIndex < 0 || currentIndex >= queue.length) {
      return null;
    }
    return queue[currentIndex];
  }
}

class QueueNotifier extends StateNotifier<QueueState> {
  QueueNotifier()
      : super(QueueState(
          queue: [],
          originalQueue: [],
          currentIndex: -1,
          shuffleEnabled: false,
          repeatMode: RepeatMode.off,
        ));

  void setQueue(List<SongEntity> songs, {int initialIndex = 0}) {
    state = state.copyWith(
      queue: songs, 
      originalQueue: List.from(songs),
      currentIndex: initialIndex,
    );
  }

  void setCurrentIndex(int index) {
    if (index >= 0 && index < state.queue.length) {
      state = state.copyWith(currentIndex: index);
    }
  }

  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final List<SongEntity> items = List.from(state.queue);
    final SongEntity item = items.removeAt(oldIndex);
    items.insert(newIndex, item);

    // Also update original queue if shuffle is off, or handle carefully
    List<SongEntity> originalItems = List.from(state.originalQueue);
    if (!state.shuffleEnabled) {
      originalItems = List.from(items);
    }

    // Keep track of the current song after reorder
    final currentSong = state.currentSong;
    int nextIndex = state.currentIndex;
    if (currentSong != null) {
      nextIndex = items.indexOf(currentSong);
    }

    state = state.copyWith(
      queue: items, 
      originalQueue: originalItems,
      currentIndex: nextIndex,
    );
  }

  void toggleShuffle() {
    final bool nextShuffle = !state.shuffleEnabled;
    List<SongEntity> nextQueue;
    int nextIndex = state.currentIndex;
    final currentSong = state.currentSong;

    if (nextShuffle) {
      // Shuffle
      nextQueue = List.from(state.queue)..shuffle();
    } else {
      // Un-shuffle (restore original order)
      nextQueue = List.from(state.originalQueue);
    }

    if (currentSong != null) {
      nextIndex = nextQueue.indexOf(currentSong);
    }

    state = state.copyWith(
      shuffleEnabled: nextShuffle,
      queue: nextQueue,
      currentIndex: nextIndex,
    );
  }

  void toggleRepeat() {
    final nextMode = RepeatMode.values[(state.repeatMode.index + 1) % RepeatMode.values.length];
    state = state.copyWith(repeatMode: nextMode);
  }
}

