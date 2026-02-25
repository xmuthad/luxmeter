import 'package:hive/hive.dart';
import '../local/hive_boxes.dart';
import '../models/measurement.dart';

class MeasurementRepository {
  Box<LightMeasurement> get _box => HiveBoxes.measurements;

  Future<void> save(LightMeasurement measurement) async {
    await _box.put(measurement.id, measurement);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> deleteAll(List<String> ids) async {
    await _box.deleteAll(ids);
  }

  List<LightMeasurement> getAll() {
    return _box.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  List<LightMeasurement> getByDateRange(DateTime start, DateTime end) {
    return _box.values
        .where((m) => m.timestamp.isAfter(start) && m.timestamp.isBefore(end))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  List<LightMeasurement> search(String query) {
    final lowerQuery = query.toLowerCase();
    return _box.values
        .where((m) =>
            m.note?.toLowerCase().contains(lowerQuery) == true ||
            m.location?.toLowerCase().contains(lowerQuery) == true ||
            m.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)))
        .toList();
  }

  Future<void> clear() async {
    await _box.clear();
  }
}
