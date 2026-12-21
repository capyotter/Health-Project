// Smoke test for the Health Project app.
//
// It checks that the home screen renders with its four navigation buttons.
// Firebase is not initialized in the test environment, so only widgets that
// do not reach into the platform plugins are exercised here.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_project/main.dart';

void main() {
  testWidgets('Home screen shows the app title and its four buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // App bar title
    expect(find.text('Welcome to Health App'), findsOneWidget);

    // The four entry points
    expect(find.text('Create Food You Own Food Diary'), findsOneWidget);
    expect(find.text('Calculate the BMI'), findsOneWidget);
    expect(find.text('Calculate Calories'), findsOneWidget);
    expect(find.text('Your Profile'), findsOneWidget);

    // Four tappable buttons in total
    expect(find.byType(ElevatedButton), findsNWidgets(4));
  });

  testWidgets('A Firebase startup failure is shown and does not hide the app',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(startupError: 'no google-services.json'));

    // The error is visible instead of a blank screen
    expect(find.textContaining('no google-services.json'), findsOneWidget);

    // ...and the home screen still renders underneath it
    expect(find.text('Welcome to Health App'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNWidgets(4));
  });
}
