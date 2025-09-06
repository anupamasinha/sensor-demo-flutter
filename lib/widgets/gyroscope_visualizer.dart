import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../providers/sensor_provider.dart';

class GyroscopeVisualizer extends StatefulWidget {
  const GyroscopeVisualizer({super.key});

  @override
  State<GyroscopeVisualizer> createState() => _GyroscopeVisualizerState();
}

class _GyroscopeVisualizerState extends State<GyroscopeVisualizer>
    with TickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorProvider>(
      builder: (context, provider, child) {
        final gyroData = provider.sensorInfo.gyroscopeData;
        
        return Column(
          children: [
            // 3D Sphere Visualization
            Container(
              height: 200,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0F3460).withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF4285F4).withOpacity(0.3),
                ),
              ),
              child: CustomPaint(
                painter: GyroscopePainter(
                  x: gyroData.x,
                  y: gyroData.y,
                  z: gyroData.z,
                ),
                child: const Center(
                  child: Text(
                    '3D Visualization',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Numeric Data Display
            Row(
              children: [
                Expanded(
                  child: _buildDataColumn(
                    'X-Axis',
                    gyroData.x,
                    const Color(0xFFE94560),
                  ),
                ),
                Expanded(
                  child: _buildDataColumn(
                    'Y-Axis',
                    gyroData.y,
                    const Color(0xFF0F9D58),
                  ),
                ),
                Expanded(
                  child: _buildDataColumn(
                    'Z-Axis',
                    gyroData.z,
                    const Color(0xFF4285F4),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Data bars
            Column(
              children: [
                _buildDataBar('X', gyroData.x, const Color(0xFFE94560)),
                const SizedBox(height: 8),
                _buildDataBar('Y', gyroData.y, const Color(0xFF0F9D58)),
                const SizedBox(height: 8),
                _buildDataBar('Z', gyroData.z, const Color(0xFF4285F4)),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildDataColumn(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.toStringAsFixed(3),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataBar(String axis, double value, Color color) {
    final normalizedValue = (value.clamp(-10.0, 10.0) + 10.0) / 20.0;
    
    return Row(
      children: [
        SizedBox(
          width: 20,
          child: Text(
            axis,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: normalizedValue,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 60,
          child: Text(
            value.toStringAsFixed(2),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class GyroscopePainter extends CustomPainter {
  final double x, y, z;

  GyroscopePainter({required this.x, required this.y, required this.z});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 3;

    // Draw outer circle (device outline)
    paint.color = Colors.white.withOpacity(0.3);
    canvas.drawCircle(center, radius, paint);

    // Draw gyroscope axes based on rotation data
    paint.strokeWidth = 3.0;

    // X-axis (red)
    paint.color = const Color(0xFFE94560);
    final xEnd = Offset(
      center.dx + (x * 10).clamp(-radius * 0.8, radius * 0.8),
      center.dy,
    );
    canvas.drawLine(center, xEnd, paint);

    // Y-axis (green) 
    paint.color = const Color(0xFF0F9D58);
    final yEnd = Offset(
      center.dx,
      center.dy + (y * 10).clamp(-radius * 0.8, radius * 0.8),
    );
    canvas.drawLine(center, yEnd, paint);

    // Z-axis visualization (blue circle size)
    paint.color = const Color(0xFF4285F4);
    paint.style = PaintingStyle.fill;
    final zRadius = (z.abs() * 5).clamp(5.0, radius * 0.3);
    canvas.drawCircle(center, zRadius, paint);

    // Center dot
    paint.color = Colors.white;
    canvas.drawCircle(center, 4, paint);
  }

  @override
  bool shouldRepaint(GyroscopePainter oldDelegate) {
    return oldDelegate.x != x || oldDelegate.y != y || oldDelegate.z != z;
  }
}


