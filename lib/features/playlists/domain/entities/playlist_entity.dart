import 'package:hive/hive.dart';
class PlaylistEntity {
  final String id;
  final String name;
  final List<int> songIds;
  PlaylistEntity({
    required this.id,
    required this.name,
    required this.songIds,
  });
  PlaylistEntity copyWith({
    String? id,
    String? name,
    List<int>? songIds,
  }) {
    return PlaylistEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      songIds: songIds ?? this.songIds,
    );
  }
}
class PlaylistEntityAdapter extends TypeAdapter<PlaylistEntity> {
  @override
  final int typeId = 2; // custom typeId, ensure it doesn't collide with SongEntity (which is 1)
  @override
  PlaylistEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlaylistEntity(
      id: fields[0] as String,
      name: fields[1] as String,
      songIds: (fields[2] as List).cast<int>(),
    );
  }
  @override
  void write(BinaryWriter writer, PlaylistEntity obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.songIds);
  }
}
