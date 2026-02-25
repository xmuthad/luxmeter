import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/light_sensor_service.dart';

final lightSensorServiceProvider = Provider<LightSensorService>((ref) {
  final service = LightSensorService();
  ref.onDispose(() => service.dispose());
  return service;
});

// 使用 StreamProvider with an initial value to avoid loading state
final luxStreamProvider = StreamProvider<double>((ref) {
  final service = ref.watch(lightSensorServiceProvider);
  // Start with 0 and then listen to the actual stream
  return service.luxStream;
});

final luxStatsProvider = StreamProvider<LightStats>((ref) {
  final service = ref.watch(lightSensorServiceProvider);
  return service.statsStream;
});

final isMeasuringProvider = StateProvider<bool>((ref) => false);

// Provider that always returns a value, never loading
final currentLuxProvider = Provider<double>((ref) {
  final asyncValue = ref.watch(luxStreamProvider);
  return asyncValue.when(
    data: (value) => value,
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// Provider that always returns stats, never loading
final currentStatsProvider = Provider<LightStats>((ref) {
  final asyncValue = ref.watch(luxStatsProvider);
  return asyncValue.when(
    data: (value) => value,
    loading: () => LightStats(
      current: 0.0,
      max: 0.0,
      min: 0.0,
      average: 0.0,
    ),
    error: (_, __) => LightStats(
      current: 0.0,
      max: 0.0,
      min: 0.0,
      average: 0.0,
    ),
  );
});
