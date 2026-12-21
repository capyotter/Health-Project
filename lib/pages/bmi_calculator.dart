import 'package:flutter/material.dart';
import '../drawer.dart';
import '../profiledatabase_helper.dart';
import '../profiledata_class.dart';

class BMICalculator extends StatefulWidget {
  const BMICalculator({Key? key}) : super(key: key);

  @override
  State<BMICalculator> createState() => _BMICalculatorState();
}

class _BMICalculatorState extends State<BMICalculator> {
  double? height;
  double? weight;
  double? bmi;
  String? heightError;
  String? weightError;

  ProfileEntry? _userProfile; // Store the user's profile

  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserProfile(); // Load the user's profile when the page is initialized
  }

  // Load the user's profile if it exists
  Future<void> _loadUserProfile() async {
    final dbHelper = DataBaseHelper.instance;
    final profileEntries = await dbHelper.getAllProfileEntries();
    if (profileEntries.isNotEmpty) {
      setState(() {
        _userProfile = profileEntries[0]; // Assuming there's only one profile
        height = _userProfile!.height;
        weight = _userProfile!.weight;
        _heightController.text = _userProfile!.height.toString();
        _weightController.text = _userProfile!.weight.toString();
        _calculateBMI(); // Automatically calculate BMI based on loaded profile data
      });
    }
  }

  // Calculate BMI based on height and weight
  void _calculateBMI() {
    if (height != null && weight != null) {
      setState(() {
        bmi = calculateBMI(height!, weight!);
      });
    }
  }

  // Validate height and weight inputs
  bool _validateInputs() {
    bool isValid = true;
    if (height == null || height! <= 0) {
      setState(() {
        heightError = 'Invalid height';
      });
      isValid = false;
    } else {
      setState(() {
        heightError = null;
      });
    }
    if (weight == null || weight! <= 0) {
      setState(() {
        weightError = 'Invalid weight';
      });
      isValid = false;
    } else {
      setState(() {
        weightError = null;
      });
    }
    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796b),
        centerTitle: true,
        title: const Text("BMI Calculator"),
      ),
      drawer: const CustomDrawerContent(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                border: Border.all(width: 5, color: Colors.lightBlue),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                bmi != null
                    ? 'Your BMI: ${bmi?.toStringAsFixed(2)}'
                    : 'Please calculate your BMI',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 80),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Enter your height (cm):',
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                if (heightError != null)
                  Text(
                    heightError!,
                    style: const TextStyle(color: Colors.red),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Enter your weight (kg):',
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                if (weightError != null)
                  Text(
                    weightError!,
                    style: const TextStyle(color: Colors.red),
                  ),
              ],
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: () {
                if (_validateInputs()) {
                  _calculateBMI();
                }
              },
              style: ElevatedButton.styleFrom(
                fixedSize: const Size(150, 50), // Adjust the size as needed
              ),
              child: const Text(
                'Calculate BMI',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

double calculateBMI(double height, double weight) {
  return weight / ((height / 100) * (height / 100));
}
