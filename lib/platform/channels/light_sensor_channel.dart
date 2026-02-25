import 'dart:async';
import 'package:flutter/services.dart';

class LightSensorChannel {
  static const MethodChannel _methodChannel =
      MethodChannel('com.luxmeter/light_sensor');
  static const EventChannel _eventChannel =
      EventChannel('com.luxmeter/light_sensor/events');

  Stream<double>? _lightStream;

  Future<bool> isAvailable() async {
    try {
      return await _methodChannel.invokeMethod<bool>('isAvailable') ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<double> getMaxRange() async {
    try {
      return await _methodChannel.invokeMethod<double>('getMaxRange') ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  Future<double> getResolution() async {
    try {
      return await _methodChannel.invokeMethod<double>('getResolution') ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  Future<bool> startListening({int samplingRate = 3}) async {
    try {
      return await _methodChannel.invokeMethod<bool>('startListening', {
            'samplingRate': samplingRate,
          }) ??
          false;
    } catch (e) {
      throw LightSensorException('启动传感器失败: $e');
    }
  }

  Future<bool> stopListening() async {
    try {
      return await _methodChannel.invokeMethod<bool>('stopListening') ?? false;
    } catch (e) {
      return false;
    }
  }

  Stream<double> get lightStream {
    _lightStream ??= _eventChannel
        .receiveBroadcastStream()
        .map((event) => (event as num).toDouble())
        .handleError((error) {
      throw LightSensorException('传感器数据错误: $error');
    });
    return _lightStream!;
  }
}

class LightSensorException implements Exception {
  final String message;
  LightSensorException(this.message);

  @override
  String toString() => 'LightSensorException: $message';
}
