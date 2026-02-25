// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'measurement.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LightMeasurementAdapter extends TypeAdapter<LightMeasurement> {
  @override
  final int typeId = 0;

  @override
  LightMeasurement read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LightMeasurement(
      id: fields[0] as String?,
      luxValue: fields[1] as double,
      timestamp: fields[2] as DateTime,
      location: fields[3] as String?,
      note: fields[4] as String?,
      latitude: fields[5] as double?,
      longitude: fields[6] as double?,
      tags: (fields[7] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, LightMeasurement obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.luxValue)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.location)
      ..writeByte(4)
      ..write(obj.note)
      ..writeByte(5)
      ..write(obj.latitude)
      ..writeByte(6)
      ..write(obj.longitude)
      ..writeByte(7)
      ..write(obj.tags);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LightMeasurementAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
