/// A pure domain entity representing a song.
/// Free from any framework annotations (no Hive, no Flutter).
class SongEntity {
  final int songId;
  String get id => songId.toString();
  final String title;
  final String artist;
  final String album;
  final String path;
  final int duration;
  final String? albumArtPath;
  final bool isFavorite;

  const SongEntity({
    required this.songId,
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    required this.duration,
    this.albumArtPath,
    this.isFavorite = false,
  });

  SongEntity copyWith({
    int? songId,
    String? title,
    String? artist,
    String? album,
    String? path,
    int? duration,
    String? albumArtPath,
    bool? isFavorite,
  }) {
    return SongEntity(
      songId: songId ?? this.songId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      path: path ?? this.path,
      duration: duration ?? this.duration,
      albumArtPath: albumArtPath ?? this.albumArtPath,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SongEntity &&
          runtimeType == other.runtimeType &&
          songId == other.songId;

  @override
  int get hashCode => songId.hashCode;

  @override
  String toString() =>
      'SongEntity(songId: $songId, title: $title, artist: $artist)';
}

