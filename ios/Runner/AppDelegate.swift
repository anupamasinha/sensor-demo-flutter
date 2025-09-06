import Flutter
import UIKit
import AVFoundation
import CoreMotion

@main
@objc class AppDelegate: FlutterAppDelegate {
    private let deviceInfoChannel = "com.example.device_info"
    private let sensorChannel = "com.example.sensors"
    private let gyroscopeStreamChannel = "com.example.sensors/gyroscope_stream"
    
    private let motionManager = CMMotionManager()
    private var gyroscopeEventSink: FlutterEventSink?
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
        
        setupDeviceInfoChannel(controller: controller)
        setupSensorChannel(controller: controller)
        setupGyroscopeStreamChannel(controller: controller)
        
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    private func setupDeviceInfoChannel(controller: FlutterViewController) {
        let deviceInfoChannel = FlutterMethodChannel(
            name: self.deviceInfoChannel,
            binaryMessenger: controller.binaryMessenger
        )
        
        deviceInfoChannel.setMethodCallHandler({ [weak self] call, result in
            switch call.method {
            case "getBatteryLevel":
                result(self?.getBatteryLevel() ?? -1.0)
            case "getDeviceName":
                result(self?.getDeviceName() ?? "Unknown Device")
            case "getOSVersion":
                result(self?.getOSVersion() ?? "Unknown Version")
            default:
                result(FlutterMethodNotImplemented)
            }
        })
    }
    
    private func setupSensorChannel(controller: FlutterViewController) {
        let sensorChannel = FlutterMethodChannel(
            name: self.sensorChannel,
            binaryMessenger: controller.binaryMessenger
        )
        
        sensorChannel.setMethodCallHandler({ [weak self] call, result in
            switch call.method {
            case "toggleFlashlight":
                if let args = call.arguments as? Dictionary<String, Any>,
                   let isOn = args["isOn"] as? Bool {
                    let success = self?.toggleFlashlight(isOn: isOn) ?? false
                    result(success)
                } else {
                    result(false)
                }
            case "getGyroscopeData":
                result(self?.getGyroscopeData() ?? ["x": 0.0, "y": 0.0, "z": 0.0])
            default:
                result(FlutterMethodNotImplemented)
            }
        })
    }
    
    private func setupGyroscopeStreamChannel(controller: FlutterViewController) {
        let gyroscopeEventChannel = FlutterEventChannel(
            name: gyroscopeStreamChannel,
            binaryMessenger: controller.binaryMessenger
        )
        
        gyroscopeEventChannel.setStreamHandler(GyroscopeStreamHandler(motionManager: motionManager))
    }
    
    private func getBatteryLevel() -> Double {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let batteryLevel = UIDevice.current.batteryLevel
        UIDevice.current.isBatteryMonitoringEnabled = false
        
        return batteryLevel >= 0 ? Double(batteryLevel * 100) : -1.0
    }
    
    private func getDeviceName() -> String {
        return UIDevice.current.name
    }
    
    private func getOSVersion() -> String {
        let version = UIDevice.current.systemVersion
        let name = UIDevice.current.systemName
        return "\(name) \(version)"
    }
    
    private func toggleFlashlight(isOn: Bool) -> Bool {
        guard let device = AVCaptureDevice.default(for: .video),
              device.hasTorch else {
            return false
        }
        
        do {
            try device.lockForConfiguration()
            device.torchMode = isOn ? .on : .off
            device.unlockForConfiguration()
            return true
        } catch {
            return false
        }
    }
    
    private func getGyroscopeData() -> [String: Double] {
        // Return default values for one-time reading
        // Real-time data should use the stream
        return ["x": 0.0, "y": 0.0, "z": 0.0]
    }
}

class GyroscopeStreamHandler: NSObject, FlutterStreamHandler {
    private let motionManager: CMMotionManager
    
    init(motionManager: CMMotionManager) {
        self.motionManager = motionManager
    }
    
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        if motionManager.isGyroAvailable {
            motionManager.gyroUpdateInterval = 0.1 // 10 Hz
            motionManager.startGyroUpdates(to: .main) { (gyroData, error) in
                if let gyroData = gyroData {
                    let data: [String: Double] = [
                        "x": gyroData.rotationRate.x,
                        "y": gyroData.rotationRate.y,
                        "z": gyroData.rotationRate.z
                    ]
                    events(data)
                } else if let error = error {
                    events(FlutterError(code: "GYROSCOPE_ERROR", 
                                      message: "Failed to read gyroscope", 
                                      details: error.localizedDescription))
                }
            }
        } else {
            events(FlutterError(code: "UNAVAILABLE", 
                              message: "Gyroscope not available", 
                              details: nil))
        }
        return nil
    }
    
    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        motionManager.stopGyroUpdates()
        return nil
    }
}
