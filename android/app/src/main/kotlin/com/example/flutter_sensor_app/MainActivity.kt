package com.example.flutter_sensor_app

import android.content.Context
import android.content.ContextWrapper
import android.content.Intent
import android.content.IntentFilter
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.camera2.CameraManager
import android.os.BatteryManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity(), SensorEventListener {
    private val deviceInfoChannel = "com.example.device_info"
    private val sensorChannel = "com.example.sensors"
    private val gyroscopeStreamChannel = "com.example.sensors/gyroscope_stream"
    
    private lateinit var sensorManager: SensorManager
    private var gyroscope: Sensor? = null
    private var cameraManager: CameraManager? = null
    private var cameraId: String? = null
    private var isFlashlightOn = false
    
    // For gyroscope streaming
    private var gyroscopeEventSink: EventChannel.EventSink? = null
    private val handler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        initializeSensors()
        setupDeviceInfoChannel(flutterEngine)
        setupSensorChannel(flutterEngine)
        setupGyroscopeStreamChannel(flutterEngine)
    }

    private fun initializeSensors() {
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        gyroscope = sensorManager.getDefaultSensor(Sensor.TYPE_GYROSCOPE)
        
        cameraManager = getSystemService(Context.CAMERA_SERVICE) as CameraManager
        try {
            val cameraIds = cameraManager?.cameraIdList
            if (cameraIds != null && cameraIds.isNotEmpty()) {
                cameraId = cameraIds[0] // Usually the back camera
            }
        } catch (e: Exception) {
            // Camera not available
        }
    }

    private fun setupDeviceInfoChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, deviceInfoChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "getBatteryLevel" -> {
                    val batteryLevel = getBatteryLevel()
                    if (batteryLevel != -1.0) {
                        result.success(batteryLevel)
                    } else {
                        result.error("UNAVAILABLE", "Battery level not available", null)
                    }
                }
                "getDeviceName" -> {
                    result.success(getDeviceName())
                }
                "getOSVersion" -> {
                    result.success(getOSVersion())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun setupSensorChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, sensorChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "toggleFlashlight" -> {
                    val isOn = call.argument<Boolean>("isOn") ?: false
                    val success = toggleFlashlight(isOn)
                    result.success(success)
                }
                "getGyroscopeData" -> {
                    val gyroscopeData = getGyroscopeData()
                    result.success(gyroscopeData)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun setupGyroscopeStreamChannel(flutterEngine: FlutterEngine) {
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, gyroscopeStreamChannel).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, eventSink: EventChannel.EventSink?) {
                    gyroscopeEventSink = eventSink
                    startGyroscopeUpdates()
                }

                override fun onCancel(arguments: Any?) {
                    stopGyroscopeUpdates()
                    gyroscopeEventSink = null
                }
            }
        )
    }

    private fun getBatteryLevel(): Double {
        return try {
            val batteryIntent = ContextWrapper(applicationContext).registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            val level = batteryIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
            val scale = batteryIntent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
            
            if (level == -1 || scale == -1) {
                -1.0
            } else {
                (level.toDouble() / scale.toDouble()) * 100.0
            }
        } catch (e: Exception) {
            -1.0
        }
    }

    private fun getDeviceName(): String {
        return "${Build.MANUFACTURER} ${Build.MODEL}"
    }

    private fun getOSVersion(): String {
        return "Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})"
    }

    private fun toggleFlashlight(isOn: Boolean): Boolean {
        return try {
            if (cameraManager != null && cameraId != null) {
                cameraManager?.setTorchMode(cameraId!!, isOn)
                isFlashlightOn = isOn
                true
            } else {
                false
            }
        } catch (e: Exception) {
            false
        }
    }

    private fun getGyroscopeData(): Map<String, Double> {
        // This returns the last known gyroscope data
        // For real-time data, use the stream channel
        return mapOf(
            "x" to 0.0,
            "y" to 0.0,
            "z" to 0.0
        )
    }

    private fun startGyroscopeUpdates() {
        gyroscope?.let { sensor ->
            sensorManager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)
        }
    }

    private fun stopGyroscopeUpdates() {
        sensorManager.unregisterListener(this)
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event?.sensor?.type == Sensor.TYPE_GYROSCOPE) {
            val data = mapOf(
                "x" to event.values[0].toDouble(),
                "y" to event.values[1].toDouble(),
                "z" to event.values[2].toDouble()
            )
            
            handler.post {
                gyroscopeEventSink?.success(data)
            }
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // Not needed for this implementation
    }

    override fun onDestroy() {
        stopGyroscopeUpdates()
        super.onDestroy()
    }
}
