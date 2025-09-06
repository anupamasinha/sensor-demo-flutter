import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../widgets/sensor_card.dart';
import '../widgets/gyroscope_visualizer.dart';
import '../widgets/flashlight_toggle.dart';

class SensorScreen extends StatefulWidget {
  const SensorScreen({super.key});

  @override
  State<SensorScreen> createState() => _SensorScreenState();
}

class _SensorScreenState extends State<SensorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SensorProvider>().initializeSensors();
    });
  }

  @override
  void dispose() {
    context.read<SensorProvider>().stopGyroscopeUpdates();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text(
          'Sensor Info',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF16213E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sensor Controls',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Interact with device sensors and hardware',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),
                
                Expanded(
                  child: Consumer<SensorProvider>(
                    builder: (context, provider, child) {
                      if (provider.isLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE94560),
                          ),
                        );
                      }
                      
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            // Flashlight Control Section
                            SensorCard(
                              title: 'Flashlight Control',
                              subtitle: 'Toggle your device flashlight',
                              icon: Icons.flashlight_on,
                              color: const Color(0xFFFF9800),
                              child: FlashlightToggle(),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Gyroscope Section
                            SensorCard(
                              title: 'Gyroscope Data',
                              subtitle: 'Real-time rotation sensor readings',
                              icon: Icons.threesixty,
                              color: const Color(0xFF4285F4),
                              child: Column(
                                children: [
                                  GyroscopeVisualizer(),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: provider.isGyroscopeActive
                                              ? () => provider.stopGyroscopeUpdates()
                                              : () => provider.startGyroscopeUpdates(),
                                          icon: Icon(
                                            provider.isGyroscopeActive
                                                ? Icons.stop
                                                : Icons.play_arrow,
                                            color: Colors.white,
                                          ),
                                          label: Text(
                                            provider.isGyroscopeActive
                                                ? 'Stop Updates'
                                                : 'Start Updates',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: provider.isGyroscopeActive
                                                ? const Color(0xFFE94560)
                                                : const Color(0xFF0F9D58),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      ElevatedButton.icon(
                                        onPressed: () => provider.getOneTimeGyroscopeReading(),
                                        icon: const Icon(
                                          Icons.refresh,
                                          color: Colors.white,
                                        ),
                                        label: const Text(
                                          'Read Once',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF4285F4),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 100), // Extra space
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


