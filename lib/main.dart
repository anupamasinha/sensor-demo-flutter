import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/platform_service.dart';
import 'providers/device_info_provider.dart';
import 'providers/sensor_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/sensor_screen.dart';

void main() {
  runApp(const DeviceInfoApp());
}

class DeviceInfoApp extends StatelessWidget {
  const DeviceInfoApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PlatformService>(
          create: (_) => PlatformService(),
        ),
        ChangeNotifierProvider<DeviceInfoProvider>(
          create: (context) => DeviceInfoProvider(
            context.read<PlatformService>(),
          ),
        ),
        ChangeNotifierProvider<SensorProvider>(
          create: (context) => SensorProvider(
            context.read<PlatformService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Device Info & Sensor App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          fontFamily: 'Inter',
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const DashboardScreen(),
          '/sensors': (context) => const SensorScreen(),
        },
      ),
    );
  }
}
