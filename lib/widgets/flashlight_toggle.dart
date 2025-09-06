import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';

class FlashlightToggle extends StatelessWidget {
  const FlashlightToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: provider.sensorInfo.isFlashlightOn
                ? const Color(0xFFFF9800).withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: provider.sensorInfo.isFlashlightOn
                  ? const Color(0xFFFF9800)
                  : Colors.white.withOpacity(0.2),
            ),
          ),
          child: Column(
            children: [
              // Animated Flashlight Icon
              GestureDetector(
                onTap: () => provider.toggleFlashlight(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: provider.sensorInfo.isFlashlightOn
                        ? const Color(0xFFFF9800)
                        : const Color(0xFF16213E),
                    border: Border.all(
                      color: provider.sensorInfo.isFlashlightOn
                          ? const Color(0xFFFFB74D)
                          : Colors.white.withOpacity(0.3),
                      width: 3,
                    ),
                    boxShadow: provider.sensorInfo.isFlashlightOn
                        ? [
                            BoxShadow(
                              color: const Color(0xFFFF9800).withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    provider.sensorInfo.isFlashlightOn
                        ? Icons.flashlight_on
                        : Icons.flashlight_off,
                    color: provider.sensorInfo.isFlashlightOn
                        ? Colors.white
                        : Colors.white.withOpacity(0.6),
                    size: 36,
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              Text(
                provider.sensorInfo.isFlashlightOn ? 'ON' : 'OFF',
                style: TextStyle(
                  color: provider.sensorInfo.isFlashlightOn
                      ? const Color(0xFFFF9800)
                      : Colors.white.withOpacity(0.6),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Toggle Switch
              Transform.scale(
                scale: 1.5,
                child: Switch(
                  value: provider.sensorInfo.isFlashlightOn,
                  onChanged: (_) => provider.toggleFlashlight(),
                  activeColor: const Color(0xFFFF9800),
                  activeTrackColor: const Color(0xFFFF9800).withOpacity(0.3),
                  inactiveThumbColor: Colors.white.withOpacity(0.6),
                  inactiveTrackColor: Colors.white.withOpacity(0.1),
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Tap icon or switch to toggle',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}


