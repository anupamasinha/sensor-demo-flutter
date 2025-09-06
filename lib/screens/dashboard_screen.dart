import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_info_provider.dart';
import '../widgets/device_info_card.dart';
import '../widgets/loading_animation.dart';
import '../widgets/error_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load device info when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceInfoProvider>().loadDeviceInfo();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text(
          'Device Info',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF16213E),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.sensors, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/sensors');
            },
            tooltip: 'Sensor Info',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<DeviceInfoProvider>().loadDeviceInfo();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<DeviceInfoProvider>(
        builder: (context, provider, child) {
          return Container(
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
                      'Device Information',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Real-time device status and information',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Loading State
                    if (provider.isLoading)
                      const Expanded(
                        child: Center(
                          child: LoadingAnimation(),
                        ),
                      )
                    
                    // Error State  
                    else if (provider.hasError)
                      Expanded(
                        child: Center(
                          child: CustomErrorWidget(
                            message: provider.errorMessage,
                            onRetry: () => provider.loadDeviceInfo(),
                          ),
                        ),
                      )
                    
                    // Success State
                    else if (provider.hasData)
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () => provider.loadDeviceInfo(),
                          backgroundColor: const Color(0xFF16213E),
                          color: const Color(0xFFE94560),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              children: [
                                DeviceInfoCard(
                                  title: 'Battery Level',
                                  value: '${provider.deviceInfo.batteryLevel.toStringAsFixed(1)}%',
                                  icon: _getBatteryIcon(provider.deviceInfo.batteryLevel),
                                  color: _getBatteryColor(provider.deviceInfo.batteryLevel),
                                  subtitle: 'Current battery charge',
                                  onTap: () => provider.refreshBatteryLevel(),
                                ),
                                const SizedBox(height: 16),
                                
                                DeviceInfoCard(
                                  title: 'Device Name',
                                  value: provider.deviceInfo.deviceName,
                                  icon: Icons.smartphone,
                                  color: const Color(0xFF0F9D58),
                                  subtitle: 'Your device model',
                                ),
                                const SizedBox(height: 16),
                                
                                DeviceInfoCard(
                                  title: 'OS Version',
                                  value: provider.deviceInfo.osVersion,
                                  icon: Icons.info_outline,
                                  color: const Color(0xFF4285F4),
                                  subtitle: 'Operating system version',
                                ),
                                const SizedBox(height: 100), // Extra space for bottom
                              ],
                            ),
                          ),
                        ),
                      )
                    
                    // Initial State
                    else
                      const Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.smartphone,
                                size: 80,
                                color: Colors.white30,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Welcome to Device Info',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tap refresh to load device information',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/sensors');
        },
        backgroundColor: const Color(0xFFE94560),
        icon: const Icon(Icons.sensors, color: Colors.white),
        label: const Text(
          'Sensors',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  IconData _getBatteryIcon(double batteryLevel) {
    if (batteryLevel > 90) return Icons.battery_full;
    if (batteryLevel > 75) return Icons.battery_6_bar;
    if (batteryLevel > 50) return Icons.battery_4_bar;
    if (batteryLevel > 25) return Icons.battery_3_bar;
    if (batteryLevel > 10) return Icons.battery_2_bar;
    return Icons.battery_1_bar;
  }

  Color _getBatteryColor(double batteryLevel) {
    if (batteryLevel > 50) return const Color(0xFF0F9D58);
    if (batteryLevel > 25) return const Color(0xFFFF9800);
    return const Color(0xFFE94560);
  }
}


