import 'package:hive_flutter/hive_flutter.dart';
import 'package:lambda/features/music_player/domain/entities/song_entity.dart';

class SongModel extends HiveObject {
  @HiveField(0)
  final int songId;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String artist;

  @HiveField(3)
  final String album;

  @HiveField(4)
  final String path;

  @HiveField(5)
  final int duration;

  @HiveField(6)
  final String? albumArtPath;

  @HiveField(7)
  bool isFavorite;

  SongModel({
    required this.songId,
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    required this.duration,
    this.albumArtPath,
    this.isFavorite = false,
  });

  /// Converts this Hive-backed model to a pure domain entity.
  SongEntity toEntity() {
    return SongEntity(
      songId: songId,
      title: title,
      artist: artist,
      album: album,
      path: path,
      duration: duration,
      albumArtPath: albumArtPath,
      isFavorite: isFavorite,
    );
  }

  /// Creates a Hive-backed model from a pure domain entity.
  static SongModel fromEntity(SongEntity entity) {
    return SongModel(
      songId: entity.songId,
      title: entity.title,
      artist: entity.artist,
      album: entity.album,
      path: entity.path,
      duration: entity.duration,
      albumArtPath: entity.albumArtPath,
      isFavorite: entity.isFavorite,
    );
  }
}

// Manual TypeAdapter since we aren't using generators
class SongModelAdapter extends TypeAdapter<SongModel> {
  @override
  final int typeId = 0;

  @override
  SongModel read(BinaryReader reader) {
    return SongModel(
      songId: reader.readInt(),
      title: reader.readString(),
      artist: reader.readString(),
      album: reader.readString(),
      path: reader.readString(),
      duration: reader.readInt(),
      albumArtPath: reader.readString(),
      isFavorite: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, SongModel obj) {
    writer.writeInt(obj.songId);
    writer.writeString(obj.title);
    writer.writeString(obj.artist);
    writer.writeString(obj.album);
    writer.writeString(obj.path);
    writer.writeInt(obj.duration);
    writer.writeString(obj.albumArtPath ?? "");
    writer.writeBool(obj.isFavorite);
  }
}

