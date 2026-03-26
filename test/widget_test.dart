import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lambda/main.dart';
import 'package:lambda/presentation/controllers/audio_providers.dart';
import 'package:lambda/domain/entities/song_entity.dart';
import 'package:lambda/domain/entities/playlist_entity.dart';
import 'package:lambda/domain/repository_interfaces/i_playlist_repository.dart';
import 'package:lambda/data/datasources/hive_service.dart';
import 'package:audio_service/audio_service.dart';
import 'package:lambda/presentation/controllers/playlist_providers.dart';

// Mock classes
class MockHiveService extends HiveService {
  @override
  Future<void> init() async {}
}

class MockAudioHandler extends BaseAudioHandler {
  @override
  Future<void> play() async {}
  @override
  Future<void> pause() async {}
}

class MockPlaylistRepository implements IPlaylistRepository {
  @override
  List<PlaylistEntity> getAllPlaylists() => [];
  @override
  Future<void> createPlaylist(String name) async {}
  @override
  Future<void> updatePlaylist(PlaylistEntity playlist) async {}
  @override
  Future<void> deletePlaylist(String id) async {}
  @override
  Future<void> addSongToPlaylist(String playlistId, int songId) async {}
  @override
  Future<void> removeSongFromPlaylist(String playlistId, int songId) async {}
}

void main() {
  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame explicitly overriding dependencies
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hiveServiceProvider.overrideWithValue(MockHiveService()),
          audioHandlerProvider.overrideWithValue(MockAudioHandler()),
          playlistRepositoryProvider.overrideWithValue(MockPlaylistRepository()),
          librarySongsProvider.overrideWith((ref) => MockLibrarySongsNotifier()),
        ],
        child: const LambdaApp(),
      ),
    );

    // Verify that the app builds to the Home screen's bottom nav bar
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Home'), findsWidgets); // Unselected tabs might also have text
    expect(find.text('Library'), findsWidgets);
  });
}

class MockLibrarySongsNotifier extends StateNotifier<List<SongEntity>> implements LibrarySongsNotifier {
  MockLibrarySongsNotifier() : super([]);

  @override
  Future<void> scanSongs() async {}
}
