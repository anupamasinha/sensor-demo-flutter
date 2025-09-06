class GyroscopeData {
  final double x;
  final double y;
  final double z;
  final DateTime timestamp;

  GyroscopeData({
    required this.x,
    required this.y,
    required this.z,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  const GyroscopeData._internal({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
  });

  GyroscopeData.zero()
      : x = 0.0,
        y = 0.0,
        z = 0.0,
        timestamp = DateTime.now();

  // Static zero instance for testing
  static final GyroscopeData staticZero = GyroscopeData(
    x: 0.0,
    y: 0.0,
    z: 0.0,
    timestamp: DateTime.fromMicrosecondsSinceEpoch(0),
  );

  GyroscopeData copyWith({
    double? x,
    double? y,
    double? z,
    DateTime? timestamp,
  }) {
    return GyroscopeData(
      x: x ?? this.x,
      y: y ?? this.y,
      z: z ?? this.z,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'GyroscopeData(x: ${x.toStringAsFixed(3)}, y: ${y.toStringAsFixed(3)}, z: ${z.toStringAsFixed(3)})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GyroscopeData &&
        other.x == x &&
        other.y == y &&
        other.z == z;
  }

  @override
  int get hashCode {
    return x.hashCode ^ y.hashCode ^ z.hashCode;
  }
}

class SensorInfo {
  final bool isFlashlightOn;
  final GyroscopeData gyroscopeData;
  final bool isFlashlightAvailable;

  const SensorInfo({
    required this.isFlashlightOn,
    required this.gyroscopeData,
    required this.isFlashlightAvailable,
  });

  SensorInfo.initial()
      : isFlashlightOn = false,
        gyroscopeData = GyroscopeData.zero(),
        isFlashlightAvailable = false;

  SensorInfo copyWith({
    bool? isFlashlightOn,
    GyroscopeData? gyroscopeData,
    bool? isFlashlightAvailable,
  }) {
    return SensorInfo(
      isFlashlightOn: isFlashlightOn ?? this.isFlashlightOn,
      gyroscopeData: gyroscopeData ?? this.gyroscopeData,
      isFlashlightAvailable: isFlashlightAvailable ?? this.isFlashlightAvailable,
    );
  }

  @override
  String toString() {
    return 'SensorInfo(isFlashlightOn: $isFlashlightOn, gyroscopeData: $gyroscopeData, isFlashlightAvailable: $isFlashlightAvailable)';
  }
}
