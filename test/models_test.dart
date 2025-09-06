import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_sensor_app/models/device_info.dart';
import 'package:flutter_sensor_app/models/sensor_data.dart';

void main() {
  group('DeviceInfo', () {
    test('constructor creates instance with correct values', () {
      const deviceInfo = DeviceInfo(
        batteryLevel: 75.5,
        deviceName: 'Test Device',
        osVersion: 'Test OS 1.0',
      );

      expect(deviceInfo.batteryLevel, 75.5);
      expect(deviceInfo.deviceName, 'Test Device');
      expect(deviceInfo.osVersion, 'Test OS 1.0');
    });

    test('empty constructor creates instance with default values', () {
      final deviceInfo = DeviceInfo.empty();

      expect(deviceInfo.batteryLevel, 0.0);
      expect(deviceInfo.deviceName, '');
      expect(deviceInfo.osVersion, '');
    });

    test('copyWith creates new instance with updated values', () {
      const original = DeviceInfo(
        batteryLevel: 75.5,
        deviceName: 'Test Device',
        osVersion: 'Test OS 1.0',
      );

      final updated = original.copyWith(batteryLevel: 80.0);

      expect(updated.batteryLevel, 80.0);
      expect(updated.deviceName, 'Test Device');
      expect(updated.osVersion, 'Test OS 1.0');
    });

    test('equality works correctly', () {
      const deviceInfo1 = DeviceInfo(
        batteryLevel: 75.5,
        deviceName: 'Test Device',
        osVersion: 'Test OS 1.0',
      );

      const deviceInfo2 = DeviceInfo(
        batteryLevel: 75.5,
        deviceName: 'Test Device',
        osVersion: 'Test OS 1.0',
      );

      const deviceInfo3 = DeviceInfo(
        batteryLevel: 80.0,
        deviceName: 'Test Device',
        osVersion: 'Test OS 1.0',
      );

      expect(deviceInfo1, equals(deviceInfo2));
      expect(deviceInfo1, isNot(equals(deviceInfo3)));
    });

    test('toString returns correct string representation', () {
      const deviceInfo = DeviceInfo(
        batteryLevel: 75.5,
        deviceName: 'Test Device',
        osVersion: 'Test OS 1.0',
      );

      final string = deviceInfo.toString();
      
      expect(string, contains('75.5'));
      expect(string, contains('Test Device'));
      expect(string, contains('Test OS 1.0'));
    });
  });

  group('GyroscopeData', () {
    test('constructor creates instance with correct values', () {
      final timestamp = DateTime.now();
      final gyroData = GyroscopeData(
        x: 1.5,
        y: -2.3,
        z: 0.8,
        timestamp: timestamp,
      );

      expect(gyroData.x, 1.5);
      expect(gyroData.y, -2.3);
      expect(gyroData.z, 0.8);
      expect(gyroData.timestamp, timestamp);
    });

    test('constructor without timestamp uses current time', () {
      final before = DateTime.now();
      final gyroData = GyroscopeData(x: 1.0, y: 2.0, z: 3.0);
      final after = DateTime.now();

      expect(gyroData.timestamp.isAfter(before.subtract(const Duration(seconds: 1))), true);
      expect(gyroData.timestamp.isBefore(after.add(const Duration(seconds: 1))), true);
    });

    test('zero constructor creates instance with zero values', () {
      final gyroData = GyroscopeData.zero();

      expect(gyroData.x, 0.0);
      expect(gyroData.y, 0.0);
      expect(gyroData.z, 0.0);
    });

    test('copyWith creates new instance with updated values', () {
      final original = GyroscopeData(x: 1.0, y: 2.0, z: 3.0);
      final updated = original.copyWith(x: 5.0);

      expect(updated.x, 5.0);
      expect(updated.y, 2.0);
      expect(updated.z, 3.0);
    });

    test('toString returns formatted string', () {
      final gyroData = GyroscopeData(x: 1.234, y: -2.567, z: 3.890);
      final string = gyroData.toString();

      expect(string, contains('1.234'));
      expect(string, contains('-2.567'));
      expect(string, contains('3.890'));
    });

    test('equality works correctly', () {
      final gyroData1 = GyroscopeData(x: 1.0, y: 2.0, z: 3.0);
      final gyroData2 = GyroscopeData(x: 1.0, y: 2.0, z: 3.0);
      final gyroData3 = GyroscopeData(x: 1.0, y: 2.0, z: 4.0);

      expect(gyroData1, equals(gyroData2));
      expect(gyroData1, isNot(equals(gyroData3)));
    });
  });

  group('SensorInfo', () {
    test('constructor creates instance with correct values', () {
      final gyroData = GyroscopeData.zero();
              final sensorInfo = SensorInfo(
        isFlashlightOn: true,
        gyroscopeData: gyroData,
        isFlashlightAvailable: true,
      );

      expect(sensorInfo.isFlashlightOn, true);
      expect(sensorInfo.gyroscopeData, gyroData);
      expect(sensorInfo.isFlashlightAvailable, true);
    });

    test('initial constructor creates instance with default values', () {
      final sensorInfo = SensorInfo.initial();

      expect(sensorInfo.isFlashlightOn, false);
      expect(sensorInfo.gyroscopeData.x, 0.0);
      expect(sensorInfo.gyroscopeData.y, 0.0);
      expect(sensorInfo.gyroscopeData.z, 0.0);
      expect(sensorInfo.isFlashlightAvailable, false);
    });

    test('copyWith creates new instance with updated values', () {
      final original = SensorInfo.initial();
      final updated = original.copyWith(isFlashlightOn: true);

      expect(updated.isFlashlightOn, true);
      expect(updated.isFlashlightAvailable, false); // Unchanged
    });

    test('toString returns correct string representation', () {
      final sensorInfo = SensorInfo.initial();
      final string = sensorInfo.toString();

      expect(string, contains('isFlashlightOn'));
      expect(string, contains('gyroscopeData'));
      expect(string, contains('isFlashlightAvailable'));
    });
  });
}
