// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_sensor_app/main.dart';

void main() {
  testWidgets('App starts with Dashboard screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DeviceInfoApp());

    // Wait for the app to initialize
    await tester.pumpAndSettle();

    // Verify that we can find the device info title
    expect(find.text('Device Information'), findsOneWidget);
    expect(find.text('Real-time device status and information'), findsOneWidget);
  });

  testWidgets('Navigation to sensor screen works', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DeviceInfoApp());
    await tester.pumpAndSettle();

    // Find and tap the sensors button
    expect(find.text('Sensors'), findsOneWidget);
    await tester.tap(find.text('Sensors'));
    await tester.pumpAndSettle();

    // Verify that we navigated to the sensor screen
    expect(find.text('Sensor Controls'), findsOneWidget);
  });
}
