import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'pages/bmi_calculator.dart';
import 'pages/calorie_calculator.dart';
import 'pages/food_list_page.dart';
import 'pages/profile_page.dart';
import 'pages/home_page.dart';
import 'pages/create_diary.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is optional for the UI: if it cannot start (no google-services.json
  // for this platform, no network, running on web/desktop, ...) the app must
  // still show its screens instead of a blank window.
  String? startupError;
  try {
    await Firebase.initializeApp();
  } catch (e, stack) {
    startupError = e.toString();
    debugPrint('Firebase.initializeApp() failed: $e');
    debugPrint('$stack');
  }

  runApp(MyApp(startupError: startupError));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.startupError});

  /// Non-null when Firebase could not be initialised at startup. It is shown
  /// as a strip above the app so the failure is visible instead of silent.
  final String? startupError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Project',
      initialRoute: "/",
      builder: (context, child) {
        final app = child ?? const SizedBox.shrink();
        if (startupError == null) {
          return app;
        }
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Material(
                color: Colors.red.shade700,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'Firebase failed to start, the rest of the app still works:\n'
                      '$startupError',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
              Expanded(child: app),
            ],
          ),
        );
      },
      routes: {
        "/": (context) => const HomePage(),
        "/profile": (context) => const ProfilePage(),
        "/bmicalculator": (context) => const BMICalculator(),
        "/caloriecalculator": (context) => const CalorieCalculator(),
        "/foodlist": (context) => const FoodListPage(),
        "/creatediary": (context) => const FoodDiaryForm(),
      },
    );
  }
}
