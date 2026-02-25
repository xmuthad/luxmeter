import 'package:hive_flutter/hive_flutter.dart';
import '../models/measurement.dart';

class HiveBoxes {
  static const String measurementsBox = 'measurements';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(LightMeasurementAdapter());

    await Hive.openBox<LightMeasurement>(measurementsBox);
    await Hive.openBox(settingsBox);
  }

  static Box<LightMeasurement> get measurements =>
      Hive.box<LightMeasurement>(measurementsBox);

  static Box get settings => Hive.box(settingsBox);

  // Calibration settings
  static double getCalibrationOffset() {
    return settings.get('calibrationOffset', defaultValue: 0.0);
  }

  static Future<void> setCalibrationOffset(double value) async {
    await settings.put('calibrationOffset', value);
  }

  static double getCalibrationMultiplier() {
    return settings.get('calibrationMultiplier', defaultValue: 1.0);
  }

  static Future<void> setCalibrationMultiplier(double value) async {
    await settings.put('calibrationMultiplier', value);
  }

  static Future<void> resetCalibration() async {
    await settings.put('calibrationOffset', 0.0);
    await settings.put('calibrationMultiplier', 1.0);
  }
}
