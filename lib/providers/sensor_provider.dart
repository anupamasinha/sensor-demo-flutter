import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/sensor_data.dart';
import '../services/platform_service.dart';

enum SensorState { idle, loading, loaded, error }

class SensorProvider with ChangeNotifier {
  final PlatformService _platformService;

  SensorProvider(this._platformService);

  SensorInfo _sensorInfo = SensorInfo.initial();
  SensorState _state = SensorState.idle;
  String _errorMessage = '';
  StreamSubscription<Map<String, double>>? _gyroscopeSubscription;

  SensorInfo get sensorInfo => _sensorInfo;
  SensorState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == SensorState.loading;
  bool get hasError => _state == SensorState.error;
  bool get isGyroscopeActive => _gyroscopeSubscription != null;

  Future<void> initializeSensors() async {
    _state = SensorState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      // Initialize sensor info with default values
      _sensorInfo = SensorInfo.initial().copyWith(
        isFlashlightAvailable: true, // We'll assume flashlight is available
      );

      _state = SensorState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = SensorState.error;
    }

    notifyListeners();
  }

  Future<void> toggleFlashlight() async {
    try {
      final newState = !_sensorInfo.isFlashlightOn;
      final result = await _platformService.toggleFlashlight(newState);
      
      if (result) {
        _sensorInfo = _sensorInfo.copyWith(isFlashlightOn: newState);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to toggle flashlight: $e';
      debugPrint(_errorMessage);
    }
  }

  void startGyroscopeUpdates() {
    _gyroscopeSubscription?.cancel();
    
    _gyroscopeSubscription = _platformService.getGyroscopeStream().listen(
      (data) {
        final gyroscopeData = GyroscopeData(
          x: data['x']!,
          y: data['y']!,
          z: data['z']!,
        );
        
        _sensorInfo = _sensorInfo.copyWith(gyroscopeData: gyroscopeData);
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Gyroscope error: $error';
        debugPrint(_errorMessage);
        _gyroscopeSubscription?.cancel();
        _gyroscopeSubscription = null;
      },
    );
  }

  void stopGyroscopeUpdates() {
    _gyroscopeSubscription?.cancel();
    _gyroscopeSubscription = null;
    
    _sensorInfo = _sensorInfo.copyWith(
      gyroscopeData: GyroscopeData.zero(),
    );
    notifyListeners();
  }

  Future<void> getOneTimeGyroscopeReading() async {
    try {
      final data = await _platformService.getGyroscopeData();
      final gyroscopeData = GyroscopeData(
        x: data['x']!,
        y: data['y']!,
        z: data['z']!,
      );
      
      _sensorInfo = _sensorInfo.copyWith(gyroscopeData: gyroscopeData);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to read gyroscope: $e';
      debugPrint(_errorMessage);
    }
  }

  void reset() {
    _gyroscopeSubscription?.cancel();
    _gyroscopeSubscription = null;
    _sensorInfo = SensorInfo.initial();
    _state = SensorState.idle;
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _gyroscopeSubscription?.cancel();
    super.dispose();
  }
}

