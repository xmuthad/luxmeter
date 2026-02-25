import 'package:flutter_test/flutter_test.dart';
import 'package:luxmeter/data/models/measurement.dart';

void main() {
  group('LightMeasurement', () {
    test('should create measurement with required fields', () {
      final measurement = LightMeasurement(
        luxValue: 500.0,
        timestamp: DateTime(2024, 1, 15, 10, 30),
      );

      expect(measurement.luxValue, equals(500.0));
      expect(measurement.timestamp, equals(DateTime(2024, 1, 15, 10, 30)));
      expect(measurement.id, isNotEmpty);
      expect(measurement.tags, isEmpty);
    });

    test('should create measurement with all fields', () {
      final measurement = LightMeasurement(
        id: 'test-id-123',
        luxValue: 1000.0,
        timestamp: DateTime(2024, 1, 15),
        location: 'Office',
        note: 'Test measurement',
        latitude: 39.9042,
        longitude: 116.4074,
        tags: ['indoor', 'work'],
      );

      expect(measurement.id, equals('test-id-123'));
      expect(measurement.luxValue, equals(1000.0));
      expect(measurement.location, equals('Office'));
      expect(measurement.note, equals('Test measurement'));
      expect(measurement.latitude, equals(39.9042));
      expect(measurement.longitude, equals(116.4074));
      expect(measurement.tags, equals(['indoor', 'work']));
    });

    test('should auto-generate id when not provided', () {
      final before = DateTime.now().millisecondsSinceEpoch;
      final measurement = LightMeasurement(
        luxValue: 100.0,
        timestamp: DateTime.now(),
      );
      final after = DateTime.now().millisecondsSinceEpoch;

      final id = int.parse(measurement.id);
      expect(id, greaterThanOrEqualTo(before));
      expect(id, lessThanOrEqualTo(after));
    });

    test('copyWith should update specified fields', () {
      final original = LightMeasurement(
        luxValue: 500.0,
        timestamp: DateTime(2024, 1, 15),
        note: 'Original note',
      );

      final copy = original.copyWith(
        luxValue: 800.0,
        note: 'Updated note',
      );

      expect(copy.luxValue, equals(800.0));
      expect(copy.note, equals('Updated note'));
      expect(copy.timestamp, equals(original.timestamp));
      expect(copy.id, equals(original.id));
    });

    test('copyWith should keep original values when not specified', () {
      final original = LightMeasurement(
        luxValue: 500.0,
        timestamp: DateTime(2024, 1, 15),
        location: 'Home',
      );

      final copy = original.copyWith();

      expect(copy.luxValue, equals(original.luxValue));
      expect(copy.timestamp, equals(original.timestamp));
      expect(copy.location, equals(original.location));
      expect(copy.id, equals(original.id));
    });

    test('should handle edge case values', () {
      final zeroLux = LightMeasurement(
        luxValue: 0.0,
        timestamp: DateTime.now(),
      );
      expect(zeroLux.luxValue, equals(0.0));

      final highLux = LightMeasurement(
        luxValue: 100000.0,
        timestamp: DateTime.now(),
      );
      expect(highLux.luxValue, equals(100000.0));

      final decimalLux = LightMeasurement(
        luxValue: 123.456,
        timestamp: DateTime.now(),
      );
      expect(decimalLux.luxValue, equals(123.456));
    });

    test('should handle empty tags list', () {
      final measurement = LightMeasurement(
        luxValue: 100.0,
        timestamp: DateTime.now(),
        tags: [],
      );
      expect(measurement.tags, isEmpty);
    });

    test('should handle null optional fields', () {
      final measurement = LightMeasurement(
        luxValue: 100.0,
        timestamp: DateTime.now(),
      );

      expect(measurement.location, isNull);
      expect(measurement.note, isNull);
      expect(measurement.latitude, isNull);
      expect(measurement.longitude, isNull);
    });
  });
}
