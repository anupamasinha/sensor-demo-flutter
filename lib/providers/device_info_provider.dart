import 'package:flutter/foundation.dart';
import '../models/device_info.dart';
import '../services/platform_service.dart';

enum DeviceInfoState { idle, loading, loaded, error }

class DeviceInfoProvider with ChangeNotifier {
  final PlatformService _platformService;

  DeviceInfoProvider(this._platformService);

  DeviceInfo _deviceInfo = DeviceInfo.empty();
  DeviceInfoState _state = DeviceInfoState.idle;
  String _errorMessage = '';

  DeviceInfo get deviceInfo => _deviceInfo;
  DeviceInfoState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == DeviceInfoState.loading;
  bool get hasError => _state == DeviceInfoState.error;
  bool get hasData => _state == DeviceInfoState.loaded;

  Future<void> loadDeviceInfo() async {
    _state = DeviceInfoState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      // Fetch all device information
      final batteryLevel = await _platformService.getBatteryLevel();
      final deviceName = await _platformService.getDeviceName();
      final osVersion = await _platformService.getOSVersion();

      _deviceInfo = DeviceInfo(
        batteryLevel: batteryLevel,
        deviceName: deviceName,
        osVersion: osVersion,
      );

      _state = DeviceInfoState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = DeviceInfoState.error;
      _deviceInfo = DeviceInfo.empty();
    }

    notifyListeners();
  }

  Future<void> refreshBatteryLevel() async {
    try {
      final batteryLevel = await _platformService.getBatteryLevel();
      _deviceInfo = _deviceInfo.copyWith(batteryLevel: batteryLevel);
      notifyListeners();
    } catch (e) {
      // Silently handle battery refresh errors
      debugPrint('Error refreshing battery level: $e');
    }
  }

  void reset() {
    _deviceInfo = DeviceInfo.empty();
    _state = DeviceInfoState.idle;
    _errorMessage = '';
    notifyListeners();
  }
}

