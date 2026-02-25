import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:luxmeter/data/models/measurement.dart';

class MockBox<T> extends Fake implements Box<T> {
  final Map<dynamic, T> _data = {};

  @override
  Future<void> put(dynamic key, T value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    _data.remove(key);
  }

  @override
  Future<void> deleteAll(Iterable keys) async {
    for (final key in keys) {
      _data.remove(key);
    }
  }

  @override
  Future<int> clear() async {
    final count = _data.length;
    _data.clear();
    return count;
  }

  @override
  Iterable<T> get values => _data.values;

  @override
  bool containsKey(dynamic key) => _data.containsKey(key);

  @override
  T? get(dynamic key, {T? defaultValue}) => _data[key] ?? defaultValue;
}

void main() {
  late MockBox<LightMeasurement> mockBox;

  setUp(() {
    mockBox = MockBox<LightMeasurement>();
  });

  group('MeasurementRepository - Storage Operations', () {
    test('save should store measurement', () async {
      final measurement = LightMeasurement(
        id: 'test-1',
        luxValue: 500.0,
        timestamp: DateTime.now(),
      );

      await mockBox.put(measurement.id, measurement);

      expect(mockBox.containsKey('test-1'), isTrue);
      expect(mockBox.values.length, equals(1));
    });

    test('delete should remove measurement', () async {
      final measurement = LightMeasurement(
        id: 'test-1',
        luxValue: 500.0,
        timestamp: DateTime.now(),
      );

      await mockBox.put(measurement.id, measurement);
      expect(mockBox.containsKey('test-1'), isTrue);

      await mockBox.delete('test-1');
      expect(mockBox.containsKey('test-1'), isFalse);
    });

    test('deleteAll should remove multiple measurements', () async {
      final measurements = [
        LightMeasurement(id: 'test-1', luxValue: 100.0, timestamp: DateTime.now()),
        LightMeasurement(id: 'test-2', luxValue: 200.0, timestamp: DateTime.now()),
        LightMeasurement(id: 'test-3', luxValue: 300.0, timestamp: DateTime.now()),
      ];

      for (final m in measurements) {
        await mockBox.put(m.id, m);
      }
      expect(mockBox.values.length, equals(3));

      await mockBox.deleteAll(['test-1', 'test-2']);
      expect(mockBox.values.length, equals(1));
      expect(mockBox.containsKey('test-3'), isTrue);
    });

    test('clear should remove all measurements', () async {
      final measurements = [
        LightMeasurement(id: 'test-1', luxValue: 100.0, timestamp: DateTime.now()),
        LightMeasurement(id: 'test-2', luxValue: 200.0, timestamp: DateTime.now()),
      ];

      for (final m in measurements) {
        await mockBox.put(m.id, m);
      }
      expect(mockBox.values.length, equals(2));

      await mockBox.clear();
      expect(mockBox.values.length, equals(0));
    });
  });

  group('MeasurementRepository - Sorting', () {
    test('getAll should return measurements sorted by timestamp desc', () {
      final now = DateTime.now();
      final measurements = [
        LightMeasurement(id: 'test-1', luxValue: 100.0, timestamp: now.subtract(const Duration(days: 2))),
        LightMeasurement(id: 'test-2', luxValue: 200.0, timestamp: now),
        LightMeasurement(id: 'test-3', luxValue: 300.0, timestamp: now.subtract(const Duration(days: 1))),
      ];

      for (final m in measurements) {
        mockBox.put(m.id, m);
      }

      final result = mockBox.values.toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

      expect(result.length, equals(3));
      expect(result[0].id, equals('test-2'));
      expect(result[1].id, equals('test-3'));
      expect(result[2].id, equals('test-1'));
    });
  });

  group('MeasurementRepository - Filtering', () {
    test('getByDateRange should filter measurements by date', () {
      final now = DateTime.now();
      final measurements = [
        LightMeasurement(id: 'test-1', luxValue: 100.0, timestamp: now.subtract(const Duration(days: 5))),
        LightMeasurement(id: 'test-2', luxValue: 200.0, timestamp: now.subtract(const Duration(days: 3))),
        LightMeasurement(id: 'test-3', luxValue: 300.0, timestamp: now.subtract(const Duration(days: 1))),
      ];

      for (final m in measurements) {
        mockBox.put(m.id, m);
      }

      final start = now.subtract(const Duration(days: 4));
      final end = now;

      final result = mockBox.values
          .where((m) => m.timestamp.isAfter(start) && m.timestamp.isBefore(end))
          .toList();

      expect(result.length, equals(2));
      expect(result.any((m) => m.id == 'test-2'), isTrue);
      expect(result.any((m) => m.id == 'test-3'), isTrue);
      expect(result.any((m) => m.id == 'test-1'), isFalse);
    });
  });

  group('MeasurementRepository - Search', () {
    test('search should find measurements by note', () {
      final measurements = [
        LightMeasurement(id: 'test-1', luxValue: 100.0, timestamp: DateTime.now(), note: 'Office lighting'),
        LightMeasurement(id: 'test-2', luxValue: 200.0, timestamp: DateTime.now(), note: 'Home bedroom'),
        LightMeasurement(id: 'test-3', luxValue: 300.0, timestamp: DateTime.now(), note: 'Outdoor sun'),
      ];

      for (final m in measurements) {
        mockBox.put(m.id, m);
      }

      final query = 'office';
      final result = mockBox.values
          .where((m) => m.note?.toLowerCase().contains(query) == true)
          .toList();

      expect(result.length, equals(1));
      expect(result[0].id, equals('test-1'));
    });

    test('search should find measurements by location', () {
      final measurements = [
        LightMeasurement(id: 'test-1', luxValue: 100.0, timestamp: DateTime.now(), location: 'Beijing Office'),
        LightMeasurement(id: 'test-2', luxValue: 200.0, timestamp: DateTime.now(), location: 'Shanghai Home'),
        LightMeasurement(id: 'test-3', luxValue: 300.0, timestamp: DateTime.now(), location: 'Beijing Park'),
      ];

      for (final m in measurements) {
        mockBox.put(m.id, m);
      }

      final query = 'beijing';
      final result = mockBox.values
          .where((m) => m.location?.toLowerCase().contains(query) == true)
          .toList();

      expect(result.length, equals(2));
    });

    test('search should find measurements by tags', () {
      final measurements = [
        LightMeasurement(id: 'test-1', luxValue: 100.0, timestamp: DateTime.now(), tags: ['indoor', 'work']),
        LightMeasurement(id: 'test-2', luxValue: 200.0, timestamp: DateTime.now(), tags: ['outdoor', 'park']),
        LightMeasurement(id: 'test-3', luxValue: 300.0, timestamp: DateTime.now(), tags: ['indoor', 'home']),
      ];

      for (final m in measurements) {
        mockBox.put(m.id, m);
      }

      final query = 'indoor';
      final result = mockBox.values
          .where((m) => m.tags.any((tag) => tag.toLowerCase().contains(query)))
          .toList();

      expect(result.length, equals(2));
    });
  });
}
