import 'package:flutter/material.dart';
import 'food_diary_page.dart';
import 'bmi_calculator.dart';
import 'calorie_calculator.dart';
import 'profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome to Health App'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            SizedBox(
              width: 500, // Set desired width
              height: 80, // Set desired height
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FoodDiaryPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero, // Set radius to zero
                  ),
                ),
                child: const Text('Create Food You Own Food Diary'),
              ),
            ),


            SizedBox(
              width: 500, // Set desired width
              height: 80, // Set desired height
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BMICalculator()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero, // Set radius to zero
                  ),
                ),
                child: const Text('Calculate the BMI'),
              ),
            ),


            SizedBox(
              width: 500, // Set desired width
              height: 80, // Set desired height
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const CalorieCalculator()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero, // Set radius to zero
                  ),
                ),
                child: const Text('Calculate Calories'),
              ),
            ),


            SizedBox(
              width: 500, // Set desired width
              height: 80, // Set desired height
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfilePage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero, // Set radius to zero
                  ),
                ),
                child: const Text('Your Profile'),
              ),
            ),


          ],
        ),
      ),
    );
  }
}
