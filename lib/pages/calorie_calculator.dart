import 'package:flutter/material.dart';
import '../drawer.dart';
import '../profiledata_class.dart';
import '../profiledatabase_helper.dart';

enum Gender { male, female }
enum ActivityLevel { sedentary, light, moderate, active, veryActive }

class CalorieCalculator extends StatefulWidget {
  const CalorieCalculator({Key? key}) : super(key: key);

  @override
  State<CalorieCalculator> createState() => _CalorieCalculatorState();
}

class _CalorieCalculatorState extends State<CalorieCalculator> {
  double? age;
  double? weight;
  double? height;
  double dailyCalories = 0;
  Gender selectedGender = Gender.male;
  ActivityLevel selectedActivityLevel = ActivityLevel.sedentary;

  ProfileEntry? _userProfile;

  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();

  String? ageError;
  String? weightError;
  String? heightError;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // Load the user's profile if it exists
  Future<void> _loadUserProfile() async {
    final dbHelper = DataBaseHelper.instance;
    final profileEntries = await dbHelper.getAllProfileEntries();
    if (profileEntries.isNotEmpty) {
      setState(() {
        _userProfile = profileEntries[0];
        age = _userProfile!.age.toDouble();
        weight = _userProfile!.weight;
        height = _userProfile!.height;
        selectedGender =
        _userProfile!.gender == 'Male' ? Gender.male : Gender.female;
        selectedActivityLevel = ActivityLevel.sedentary;
        _ageController.text = _userProfile!.age.toString();
        _weightController.text = _userProfile!.weight.toString();
        _heightController.text = _userProfile!.height.toString();
        _calculateCalories();
      });
    }
  }

  // Calculate calories based on age, weight, height, gender, and activity level
  void _calculateCalories() {
    if (age != null && weight != null && height != null) {
      setState(() {
        dailyCalories = calculateDailyCalories(
          age!,
          weight!,
          height!,
          selectedGender,
          selectedActivityLevel,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796b),
        centerTitle: true,
        title: const Text("Calorie Calculator"),
      ),
      drawer: const CustomDrawerContent(),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            const SizedBox(height: 50),

            Text(ageError ?? '', style: const TextStyle(color: Colors.red)),
            Text(weightError ?? '', style: const TextStyle(color: Colors.red)),
            Text(heightError ?? '', style: const TextStyle(color: Colors.red)),

            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                border: Border.all(width: 5, color: Colors.lightBlue),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                dailyCalories > 0
                    ? 'Daily Calorie Intake: ${dailyCalories.toStringAsFixed(2)} kcal'
                    : 'Please calculate your daily calories',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const Text('Select Gender:'),
                    const SizedBox(height: 10),
                    DropdownButton<Gender>(
                      value: selectedGender,
                      onChanged: (Gender? newValue) {
                        setState(() {
                          selectedGender = newValue!;
                        });
                      },
                      items: const [
                        DropdownMenuItem(
                          value: Gender.male,
                          child: Text('Male'),
                        ),
                        DropdownMenuItem(
                          value: Gender.female,
                          child: Text('Female'),
                        ),
                      ],
                    ),
                  ],
                ),

                Column(
                  children: [
                    const Text('Select Activity Level:'),
                    const SizedBox(height: 10),
                    DropdownButton<ActivityLevel>(
                      value: selectedActivityLevel,
                      onChanged: (ActivityLevel? newValue) {
                        setState(() {
                          selectedActivityLevel = newValue!;
                        });
                      },
                      items: const [
                        DropdownMenuItem(
                          value: ActivityLevel.sedentary,
                          child: Text('Sedentary'),
                        ),
                        DropdownMenuItem(
                          value: ActivityLevel.light,
                          child: Text('Light'),
                        ),
                        DropdownMenuItem(
                          value: ActivityLevel.moderate,
                          child: Text('Moderate'),
                        ),
                        DropdownMenuItem(
                          value: ActivityLevel.active,
                          child: Text('Active'),
                        ),
                        DropdownMenuItem(
                          value: ActivityLevel.veryActive,
                          child: Text('Very Active'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Enter your age:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(width: 30),
                SizedBox(
                  width: 70,
                  child: TextFormField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        age = double.tryParse(value);
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Enter your weight (kg):', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(width: 30),
                SizedBox(
                  width: 70,
                  child: TextFormField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        weight = double.tryParse(value);
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Enter your height (cm):', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(width: 30),
                SizedBox(
                  width: 70,
                  child: TextFormField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        height = double.tryParse(value);
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  ageError = null;
                  weightError = null;
                  heightError = null;
                });

                if (_ageController.text.isEmpty) {
                  setState(() {
                    ageError = 'Please enter your age';
                  });
                } else {
                  age = double.tryParse(_ageController.text);
                }

                if (_weightController.text.isEmpty) {
                  setState(() {
                    weightError = 'Please enter your weight';
                  });
                } else {
                  weight = double.tryParse(_weightController.text);
                }

                if (_heightController.text.isEmpty) {
                  setState(() {
                    heightError = 'Please enter your height';
                  });
                } else {
                  height = double.tryParse(_heightController.text);
                }

                // Calculate calories only if input is valid
                if (age != null && weight != null && height != null) {
                  _calculateCalories();
                }
              },
              style: ElevatedButton.styleFrom(
                fixedSize: const Size(200, 50), // Adjust the size as needed
              ),
              child: const Text(
                'Calculate Calories',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double calculateDailyCalories(
      double age,
      double weight,
      double height,
      Gender gender,
      ActivityLevel activityLevel,
      ) {
    double bmr = (gender == Gender.male)
        ? 88.362 + (13.397 * weight) + (4.799 * height) - (5.677 * age)
        : 447.593 + (9.247 * weight) + (3.098 * height) - (4.330 * age);

    double activityFactor = 1.2;

    if (activityLevel == ActivityLevel.light) {
      activityFactor = 1.375;
    } else if (activityLevel == ActivityLevel.moderate) {
      activityFactor = 1.55;
    } else if (activityLevel == ActivityLevel.active) {
      activityFactor = 1.725;
    } else if (activityLevel == ActivityLevel.veryActive) {
      activityFactor = 1.9;
    }

    return bmr * activityFactor;
  }
}
