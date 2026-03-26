import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lambda/core/services/audio_engine_service.dart';
import 'package:lambda/core/services/hive_service.dart';
import 'package:lambda/core/services/music_scanner_service.dart';
import 'package:lambda/features/music_player/data/repositories/audio_repository_impl.dart';
import 'package:lambda/core/repositories/local_storage_repository_impl.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';
import 'package:lambda/features/music_player/domain/usecases/get_local_songs_use_case.dart';
import 'package:lambda/features/music_player/domain/usecases/play_song_use_case.dart';
import 'package:lambda/features/music_player/domain/repositories/i_audio_repository.dart';
import 'package:lambda/core/repositories/i_local_storage_repository.dart';
import 'package:lambda/features/music_player/presentation/controllers/queue_notifier.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:lambda/core/services/palette_service.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';

// ── UI State ─────────────────────────────────────────────────────────────────

final queueNotifierProvider = StateNotifierProvider<QueueNotifier, QueueState>((ref) {
  return QueueNotifier();
});

final navigationIndexProvider = StateProvider<int>((ref) => 0);
final currentSongProvider = Provider<SongEntity?>((ref) => ref.watch(queueNotifierProvider).currentSong);
final isPlayingProvider = StateProvider<bool>((ref) => false);

final _audioQueryProvider = Provider((ref) => OnAudioQuery());

final paletteProvider = FutureProvider<PaletteInfo>((ref) async {
  final currentSong = ref.watch(currentSongProvider);
  if (currentSong == null) {
      return PaletteInfo(
        primary: AppThemePalette.primaryAccent, 
        accent: AppThemePalette.subtleAccent, 
        background: AppThemePalette.background,
        secondary: AppThemePalette.secondarySurface,
        surface: AppThemePalette.surface,
        onSurface: AppThemePalette.softHighlight,
      );
  }
  
  try {
    final Uint8List? artwork = await ref.watch(_audioQueryProvider).queryArtwork(
      currentSong.songId,
      ArtworkType.AUDIO,
    );

    if (artwork != null) {
      final imageProvider = MemoryImage(artwork);
      return await PaletteService.extractPalette(imageProvider);
    }
  } catch (e) {
    debugPrint("Error fetching artwork palette: $e");
  }
  return PaletteInfo(
    primary: AppThemePalette.primaryAccent, 
    accent: AppThemePalette.subtleAccent, 
    background: AppThemePalette.background,
    secondary: AppThemePalette.secondarySurface,
    surface: AppThemePalette.surface,
    onSurface: AppThemePalette.softHighlight,
  );
});

// ── Data Layer (file-private — presentation cannot access) ───────────────────

final hiveServiceProvider = Provider((ref) => HiveService());
final _musicScannerProvider = Provider((ref) => MusicScannerService());

final audioHandlerProvider = Provider<AudioHandler>((ref) {
  throw UnimplementedError('Must be overridden with actual AudioHandler');
});

Future<AudioHandler> initAudioService() async {
  return await AudioService.init(
    builder: () => LambdaAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
      androidNotificationChannelName: 'Audio playback',
      androidNotificationOngoing: true,
    ),
  );
}

void setupAudioHandlerListeners(ProviderContainer container, LambdaAudioHandler handler) {
  container.listen<QueueState>(queueNotifierProvider, (previous, next) {
    handler.updateQueueState(
      next.queue,
      next.currentIndex,
      next.shuffleEnabled,
      next.repeatMode.index,
    );
  }, fireImmediately: true);

  handler.onIndexChanged = (index) {
    container.read(queueNotifierProvider.notifier).setCurrentIndex(index);
  };

  handler.playbackState.listen((state) {
    container.read(isPlayingProvider.notifier).state = state.playing;
  });
}

// ── Repositories ─────────────────────────────────────────────────────────────

final audioRepositoryProvider = Provider<IAudioRepository>((ref) {
  return AudioRepositoryImpl(ref.watch(audioHandlerProvider));
});

final localStorageRepositoryProvider =
    Provider<ILocalStorageRepository>((ref) {
  return LocalStorageRepositoryImpl(
    ref.watch(hiveServiceProvider),
    ref.watch(_musicScannerProvider),
  );
});

// ── Use Cases ────────────────────────────────────────────────────────────────

final getLocalSongsUseCaseProvider = Provider((ref) {
  return GetLocalSongsUseCase(ref.watch(localStorageRepositoryProvider));
});

final playSongUseCaseProvider = Provider((ref) {
  return PlaySongUseCase(ref.watch(audioRepositoryProvider));
});

// ── Library Songs ────────────────────────────────────────────────────────────

final librarySongsProvider =
    StateNotifierProvider<LibrarySongsNotifier, List<SongEntity>>((ref) {
  return LibrarySongsNotifier(ref.watch(localStorageRepositoryProvider));
});

class LibrarySongsNotifier extends StateNotifier<List<SongEntity>> {
  final ILocalStorageRepository _repository;

  LibrarySongsNotifier(this._repository) : super([]) {
    _loadFromCache();
  }

  void _loadFromCache() {
    state = _repository.getCachedSongs();
  }

  Future<void> scanSongs() async {
    final songs = await _repository.scanAndCacheSongs();
    if (songs.isNotEmpty) {
      state = songs;
    }
  }
}

