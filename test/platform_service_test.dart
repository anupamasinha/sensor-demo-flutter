import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_sensor_app/services/platform_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlatformService', () {
    late PlatformService platformService;
    late List<MethodCall> methodCalls;

    setUp(() {
      platformService = PlatformService();
      methodCalls = <MethodCall>[];
    });

    group('Device Info Methods', () {
      setUp(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.device_info'),
          (MethodCall methodCall) async {
            methodCalls.add(methodCall);
            
            switch (methodCall.method) {
              case 'getBatteryLevel':
                return 75.5;
              case 'getDeviceName':
                return 'Test Device';
              case 'getOSVersion':
                return 'Test OS 1.0';
              default:
                return null;
            }
          },
        );
      });

      tearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.device_info'),
          null,
        );
        methodCalls.clear();
      });

      test('getBatteryLevel returns correct value', () async {
        final result = await platformService.getBatteryLevel();
        
        expect(result, 75.5);
        expect(methodCalls, hasLength(1));
        expect(methodCalls.first.method, 'getBatteryLevel');
      });

      test('getDeviceName returns correct value', () async {
        final result = await platformService.getDeviceName();
        
        expect(result, 'Test Device');
        expect(methodCalls, hasLength(1));
        expect(methodCalls.first.method, 'getDeviceName');
      });

      test('getOSVersion returns correct value', () async {
        final result = await platformService.getOSVersion();
        
        expect(result, 'Test OS 1.0');
        expect(methodCalls, hasLength(1));
        expect(methodCalls.first.method, 'getOSVersion');
      });

      test('getBatteryLevel throws exception on platform error', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.device_info'),
          (MethodCall methodCall) async {
            throw PlatformException(
              code: 'UNAVAILABLE',
              message: 'Battery level not available',
            );
          },
        );

        expect(
          () => platformService.getBatteryLevel(),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('Sensor Methods', () {
      setUp(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.sensors'),
          (MethodCall methodCall) async {
            methodCalls.add(methodCall);
            
            switch (methodCall.method) {
              case 'toggleFlashlight':
                final isOn = methodCall.arguments['isOn'] as bool;
                return isOn; // Return the same state
              case 'getGyroscopeData':
                return {
                  'x': 1.5,
                  'y': -2.3,
                  'z': 0.8,
                };
              default:
                return null;
            }
          },
        );
      });

      tearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.sensors'),
          null,
        );
        methodCalls.clear();
      });

      test('toggleFlashlight turns on successfully', () async {
        final result = await platformService.toggleFlashlight(true);
        
        expect(result, true);
        expect(methodCalls, hasLength(1));
        expect(methodCalls.first.method, 'toggleFlashlight');
        expect(methodCalls.first.arguments['isOn'], true);
      });

      test('toggleFlashlight turns off successfully', () async {
        final result = await platformService.toggleFlashlight(false);
        
        expect(result, false);
        expect(methodCalls, hasLength(1));
        expect(methodCalls.first.method, 'toggleFlashlight');
        expect(methodCalls.first.arguments['isOn'], false);
      });

      test('getGyroscopeData returns correct values', () async {
        final result = await platformService.getGyroscopeData();
        
        expect(result['x'], 1.5);
        expect(result['y'], -2.3);
        expect(result['z'], 0.8);
        expect(methodCalls, hasLength(1));
        expect(methodCalls.first.method, 'getGyroscopeData');
      });

      test('getGyroscopeData throws exception on platform error', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.sensors'),
          (MethodCall methodCall) async {
            throw PlatformException(
              code: 'SENSOR_ERROR',
              message: 'Gyroscope not available',
            );
          },
        );

        expect(
          () => platformService.getGyroscopeData(),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}


