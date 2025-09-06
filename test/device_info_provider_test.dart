import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_sensor_app/providers/device_info_provider.dart';
import 'package:flutter_sensor_app/services/platform_service.dart';
import 'package:flutter_sensor_app/models/device_info.dart';

import 'device_info_provider_test.mocks.dart';

@GenerateMocks([PlatformService])
void main() {
  group('DeviceInfoProvider', () {
    late DeviceInfoProvider provider;
    late MockPlatformService mockPlatformService;

    setUp(() {
      mockPlatformService = MockPlatformService();
      provider = DeviceInfoProvider(mockPlatformService);
    });

    test('initial state is correct', () {
      expect(provider.state, DeviceInfoState.idle);
      expect(provider.deviceInfo, DeviceInfo.empty());
      expect(provider.errorMessage, '');
      expect(provider.isLoading, false);
      expect(provider.hasError, false);
      expect(provider.hasData, false);
    });

    test('loadDeviceInfo success updates state correctly', () async {
      // Arrange
      when(mockPlatformService.getBatteryLevel()).thenAnswer((_) async => 85.0);
      when(mockPlatformService.getDeviceName()).thenAnswer((_) async => 'Test Phone');
      when(mockPlatformService.getOSVersion()).thenAnswer((_) async => 'Android 13');

      // Act
      await provider.loadDeviceInfo();

      // Assert
      expect(provider.state, DeviceInfoState.loaded);
      expect(provider.deviceInfo.batteryLevel, 85.0);
      expect(provider.deviceInfo.deviceName, 'Test Phone');
      expect(provider.deviceInfo.osVersion, 'Android 13');
      expect(provider.hasData, true);
      expect(provider.isLoading, false);
      expect(provider.hasError, false);
    });

    test('loadDeviceInfo failure updates state correctly', () async {
      // Arrange
      when(mockPlatformService.getBatteryLevel())
          .thenThrow(Exception('Battery error'));

      // Act
      await provider.loadDeviceInfo();

      // Assert
      expect(provider.state, DeviceInfoState.error);
      expect(provider.hasError, true);
      expect(provider.errorMessage, contains('Battery error'));
      expect(provider.deviceInfo, DeviceInfo.empty());
      expect(provider.isLoading, false);
      expect(provider.hasData, false);
    });

    test('refreshBatteryLevel updates battery level only', () async {
      // Arrange - Initial load
      when(mockPlatformService.getBatteryLevel()).thenAnswer((_) async => 85.0);
      when(mockPlatformService.getDeviceName()).thenAnswer((_) async => 'Test Phone');
      when(mockPlatformService.getOSVersion()).thenAnswer((_) async => 'Android 13');
      await provider.loadDeviceInfo();

      // Arrange - Battery refresh
      when(mockPlatformService.getBatteryLevel()).thenAnswer((_) async => 70.0);

      // Act
      await provider.refreshBatteryLevel();

      // Assert
      expect(provider.deviceInfo.batteryLevel, 70.0);
      expect(provider.deviceInfo.deviceName, 'Test Phone'); // Unchanged
      expect(provider.deviceInfo.osVersion, 'Android 13'); // Unchanged
    });

    test('reset resets state correctly', () async {
      // Arrange - Load some data first
      when(mockPlatformService.getBatteryLevel()).thenAnswer((_) async => 85.0);
      when(mockPlatformService.getDeviceName()).thenAnswer((_) async => 'Test Phone');
      when(mockPlatformService.getOSVersion()).thenAnswer((_) async => 'Android 13');
      await provider.loadDeviceInfo();

      // Act
      provider.reset();

      // Assert
      expect(provider.state, DeviceInfoState.idle);
      expect(provider.deviceInfo, DeviceInfo.empty());
      expect(provider.errorMessage, '');
      expect(provider.isLoading, false);
      expect(provider.hasError, false);
      expect(provider.hasData, false);
    });

    test('loading state is set correctly during loadDeviceInfo', () async {
      // Arrange
      when(mockPlatformService.getBatteryLevel()).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return 85.0;
      });
      when(mockPlatformService.getDeviceName()).thenAnswer((_) async => 'Test Phone');
      when(mockPlatformService.getOSVersion()).thenAnswer((_) async => 'Android 13');

      // Act
      final future = provider.loadDeviceInfo();
      
      // Assert - Check loading state immediately
      expect(provider.isLoading, true);
      expect(provider.state, DeviceInfoState.loading);

      await future;

      // Assert - Check final state
      expect(provider.isLoading, false);
      expect(provider.state, DeviceInfoState.loaded);
    });
  });
}


