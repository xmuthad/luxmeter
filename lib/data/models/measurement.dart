import 'package:hive/hive.dart';

part 'measurement.g.dart';

@HiveType(typeId: 0)
class LightMeasurement extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double luxValue;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final String? location;

  @HiveField(4)
  final String? note;

  @HiveField(5)
  final double? latitude;

  @HiveField(6)
  final double? longitude;

  @HiveField(7)
  final List<String> tags;

  LightMeasurement({
    String? id,
    required this.luxValue,
    required this.timestamp,
    this.location,
    this.note,
    this.latitude,
    this.longitude,
    this.tags = const [],
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  LightMeasurement copyWith({
    double? luxValue,
    DateTime? timestamp,
    String? location,
    String? note,
    double? latitude,
    double? longitude,
    List<String>? tags,
  }) {
    return LightMeasurement(
      id: id,
      luxValue: luxValue ?? this.luxValue,
      timestamp: timestamp ?? this.timestamp,
      location: location ?? this.location,
      note: note ?? this.note,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'luxValue': luxValue,
      'timestamp': timestamp.toIso8601String(),
      'location': location,
      'note': note,
      'latitude': latitude,
      'longitude': longitude,
      'tags': tags,
    };
  }

  factory LightMeasurement.fromMap(Map<String, dynamic> map) {
    return LightMeasurement(
      id: map['id'],
      luxValue: map['luxValue'],
      timestamp: DateTime.parse(map['timestamp']),
      location: map['location'],
      note: map['note'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      tags: List<String>.from(map['tags'] ?? []),
    );
  }
}
