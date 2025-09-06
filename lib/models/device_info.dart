class DeviceInfo {
  final double batteryLevel;
  final String deviceName;
  final String osVersion;

  const DeviceInfo({
    required this.batteryLevel,
    required this.deviceName,
    required this.osVersion,
  });

  const DeviceInfo.empty()
      : batteryLevel = 0.0,
        deviceName = '',
        osVersion = '';

  DeviceInfo copyWith({
    double? batteryLevel,
    String? deviceName,
    String? osVersion,
  }) {
    return DeviceInfo(
      batteryLevel: batteryLevel ?? this.batteryLevel,
      deviceName: deviceName ?? this.deviceName,
      osVersion: osVersion ?? this.osVersion,
    );
  }

  @override
  String toString() {
    return 'DeviceInfo(batteryLevel: $batteryLevel, deviceName: $deviceName, osVersion: $osVersion)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeviceInfo &&
        other.batteryLevel == batteryLevel &&
        other.deviceName == deviceName &&
        other.osVersion == osVersion;
  }

  @override
  int get hashCode {
    return batteryLevel.hashCode ^ deviceName.hashCode ^ osVersion.hashCode;
  }
}
