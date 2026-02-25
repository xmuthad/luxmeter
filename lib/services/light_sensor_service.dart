import 'dart:async';
import 'dart:math';
import '../data/local/hive_boxes.dart';
import '../platform/channels/light_sensor_channel.dart';

class SensorPermissionDeniedException implements Exception {
  final String message;
  SensorPermissionDeniedException([this.message = '传感器权限被拒绝']);
  @override
  String toString() => message;
}

class SensorNotAvailableException implements Exception {
  final String message;
  SensorNotAvailableException([this.message = '传感器不可用']);
  @override
  String toString() => message;
}

class SensorInitializationException implements Exception {
  final String message;
  SensorInitializationException([this.message = '传感器初始化失败']);
  @override
  String toString() => message;
}

class LightSensorService {
  final LightSensorChannel _channel = LightSensorChannel();

  StreamSubscription<double>? _subscription;
  final _luxController = StreamController<double>.broadcast();
  final _statsController = StreamController<LightStats>.broadcast();

  final List<double> _buffer = [];
  final int _bufferSize = 5;

  double _maxLux = 0.0;
  double _minLux = double.infinity;
  double _sumLux = 0.0;
  int _count = 0;

  bool _isRunning = false;
  double _calibrationOffset = 0.0;
  double _calibrationMultiplier = 1.0;

  Stream<double> get luxStream => _luxController.stream;
  Stream<LightStats> get statsStream => _statsController.stream;
  bool get isRunning => _isRunning;

  Future<bool> initialize() async {
    try {
      // Load calibration settings from storage
      _calibrationOffset = HiveBoxes.getCalibrationOffset();
      _calibrationMultiplier = HiveBoxes.getCalibrationMultiplier();
      return await _channel.isAvailable();
    } catch (e) {
      throw SensorInitializationException('检查传感器可用性失败: $e');
    }
  }

  Future<void> start({int samplingRate = 3}) async {
    if (_isRunning) return;

    try {
      final isAvailable = await _channel.isAvailable();
      if (!isAvailable) {
        throw SensorNotAvailableException('设备不支持光线传感器');
      }

      final success = await _channel.startListening(samplingRate: samplingRate);
      if (!success) {
        throw SensorInitializationException('启动传感器失败');
      }

      _isRunning = true;
      _resetStats();

      _subscription = _channel.lightStream.listen(
        (rawLux) {
          try {
            final calibratedLux = _applyCalibration(rawLux);
            final smoothedLux = _smoothValue(calibratedLux);

            _luxController.add(smoothedLux);
            _updateStats(smoothedLux);
          } catch (e) {
            _luxController.addError('数据处理错误: $e');
          }
        },
        onError: (error) {
          _handleStreamError(error);
        },
        onDone: () {
          _isRunning = false;
        },
      );
    } on SensorNotAvailableException {
      rethrow;
    } on SensorPermissionDeniedException {
      rethrow;
    } catch (e) {
      if (e.toString().contains('permission') ||
          e.toString().contains('Permission')) {
        throw SensorPermissionDeniedException('需要传感器/相机权限');
      }
      throw SensorInitializationException('启动失败: $e');
    }
  }

  void _handleStreamError(dynamic error) {
    String errorMessage = '传感器数据流错误';

    if (error.toString().contains('permission') ||
        error.toString().contains('Permission')) {
      errorMessage = '权限被拒绝，无法获取传感器数据';
      _luxController.addError(SensorPermissionDeniedException(errorMessage));
    } else if (error.toString().contains('unavailable') ||
        error.toString().contains('not available')) {
      errorMessage = '传感器不可用';
      _luxController.addError(SensorNotAvailableException(errorMessage));
    } else {
      _luxController.addError('$errorMessage: $error');
    }

    _isRunning = false;
  }

  Future<void> stop() async {
    try {
      await _subscription?.cancel();
      _subscription = null;
      await _channel.stopListening();
    } catch (e) {
      // 停止时的错误可以忽略
    } finally {
      _isRunning = false;
    }
  }

  double _applyCalibration(double rawValue) {
    return (rawValue + _calibrationOffset) * _calibrationMultiplier;
  }

  double _smoothValue(double value) {
    _buffer.add(value);
    if (_buffer.length > _bufferSize) {
      _buffer.removeAt(0);
    }
    return _buffer.reduce((a, b) => a + b) / _buffer.length;
  }

  void _updateStats(double lux) {
    _maxLux = max(_maxLux, lux);
    _minLux = min(_minLux, lux);
    _sumLux += lux;
    _count++;

    _statsController.add(LightStats(
      current: lux,
      max: _maxLux,
      min: _minLux == double.infinity ? 0.0 : _minLux,
      average: _sumLux / _count,
    ));
  }

  void _resetStats() {
    _buffer.clear();
    _maxLux = 0.0;
    _minLux = double.infinity;
    _sumLux = 0.0;
    _count = 0;
  }

  Future<void> setCalibration({double offset = 0.0, double multiplier = 1.0}) async {
    _calibrationOffset = offset;
    _calibrationMultiplier = multiplier;
    // Save to persistent storage
    await HiveBoxes.setCalibrationOffset(offset);
    await HiveBoxes.setCalibrationMultiplier(multiplier);
  }

  void dispose() {
    stop();
    _luxController.close();
    _statsController.close();
  }
}

class LightStats {
  final double current;
  final double max;
  final double min;
  final double average;

  LightStats({
    required this.current,
    required this.max,
    required this.min,
    required this.average,
  });
}
