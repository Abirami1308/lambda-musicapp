import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:lambda/features/music_player/presentation/controllers/audio_providers.dart';
import 'package:lambda/features/music_player/presentation/screens/now_playing_screen.dart';
import 'package:lambda/core/services/palette_service.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = "";

  @override
  Widget build(BuildContext context) {
    final songs = ref.watch(librarySongsProvider);
    final filteredSongs = songs.where((song) {
      final q = _query.toLowerCase();
      return song.title.toLowerCase().contains(q) ||
             song.artist.toLowerCase().contains(q) ||
             song.album.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppThemePalette.background,
      appBar: AppBar(
        backgroundColor: AppThemePalette.background,
        elevation: 0,
        title: Text(
          "Search",
          style: TextStyle(color: Color(0xFFEAF6F6), fontWeight: FontWeight.w900, fontSize: 24),
        ),
      ),
      body: Column(
        children: [
          // 1. Modern Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                color: AppThemePalette.surface.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _query = val),
                style: const TextStyle(color: Color(0xFFEAF6F6)),
                decoration: InputDecoration(
                  hintText: "What do you want to listen to?",
                  hintStyle: TextStyle(color: AppThemePalette.softHighlight.withValues(alpha: 0.4), fontWeight: FontWeight.w500),
                  border: InputBorder.none,
                  prefixIcon: const Icon(Icons.search_rounded, color: AppThemePalette.softHighlight),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          // 2. Results or Empty State
          Expanded(
            child: filteredSongs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _query.isEmpty ? Icons.explore_rounded : Icons.search_off_rounded, 
                          size: 80, 
                          color: Colors.white.withValues(alpha: 0.1)
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _query.isEmpty ? "Find your favorites" : "No results for '$_query'",
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100, top: 10),
                    physics: const BouncingScrollPhysics(),
                    itemCount: filteredSongs.length,
                    itemBuilder: (context, index) {
                      final song = filteredSongs[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppThemePalette.surface.withValues(alpha: 0.2),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: QueryArtworkWidget(
                              id: song.songId,
                              type: ArtworkType.AUDIO,
                              artworkWidth: 50,
                              artworkHeight: 50,
                              artworkFit: BoxFit.cover,
                              nullArtworkWidget: Container(
                                width: 50, height: 50,
                                color: AppThemePalette.surface,
                                child: const Icon(Icons.music_note, color: AppThemePalette.softHighlight),
                              ),
                            ),
                          ),
                          title: Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFFEAF6F6), fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            song.artist,
                            style: TextStyle(color: AppThemePalette.softHighlight.withValues(alpha: 0.6), fontSize: 13),
                          ),
                          onTap: () {
                            ref.read(queueNotifierProvider.notifier).setQueue(filteredSongs, initialIndex: index);
                            ref.read(audioRepositoryProvider).skipToQueueItem(index);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const NowPlayingScreen()),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

