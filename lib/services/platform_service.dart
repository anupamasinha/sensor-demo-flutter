import 'package:flutter/services.dart';

class PlatformService {
  static const MethodChannel _deviceChannel =
      MethodChannel('com.example.device_info');
  static const MethodChannel _sensorChannel =
      MethodChannel('com.example.sensors');

  // Device Info Methods
  Future<double> getBatteryLevel() async {
    try {
      final double batteryLevel = await _deviceChannel.invokeMethod('getBatteryLevel');
      return batteryLevel;
    } on PlatformException catch (e) {
      throw Exception('Failed to get battery level: ${e.message}');
    }
  }

  Future<String> getDeviceName() async {
    try {
      final String deviceName = await _deviceChannel.invokeMethod('getDeviceName');
      return deviceName;
    } on PlatformException catch (e) {
      throw Exception('Failed to get device name: ${e.message}');
    }
  }

  Future<String> getOSVersion() async {
    try {
      final String osVersion = await _deviceChannel.invokeMethod('getOSVersion');
      return osVersion;
    } on PlatformException catch (e) {
      throw Exception('Failed to get OS version: ${e.message}');
    }
  }

  // Sensor Methods
  Future<bool> toggleFlashlight(bool isOn) async {
    try {
      final bool result = await _sensorChannel.invokeMethod('toggleFlashlight', {
        'isOn': isOn,
      });
      return result;
    } on PlatformException catch (e) {
      throw Exception('Failed to toggle flashlight: ${e.message}');
    }
  }

  Future<Map<String, double>> getGyroscopeData() async {
    try {
      final Map<dynamic, dynamic> result = 
          await _sensorChannel.invokeMethod('getGyroscopeData');
      return {
        'x': result['x']?.toDouble() ?? 0.0,
        'y': result['y']?.toDouble() ?? 0.0,
        'z': result['z']?.toDouble() ?? 0.0,
      };
    } on PlatformException catch (e) {
      throw Exception('Failed to get gyroscope data: ${e.message}');
    }
  }

  // Stream for continuous gyroscope updates
  static const EventChannel _gyroscopeEventChannel =
      EventChannel('com.example.sensors/gyroscope_stream');

  Stream<Map<String, double>>? _gyroscopeStream;

  Stream<Map<String, double>> getGyroscopeStream() {
    _gyroscopeStream ??= _gyroscopeEventChannel
        .receiveBroadcastStream()
        .map((dynamic event) {
      final Map<dynamic, dynamic> data = event as Map<dynamic, dynamic>;
      return {
        'x': data['x']?.toDouble() ?? 0.0,
        'y': data['y']?.toDouble() ?? 0.0,
        'z': data['z']?.toDouble() ?? 0.0,
      };
    });
    return _gyroscopeStream!;
  }
}

