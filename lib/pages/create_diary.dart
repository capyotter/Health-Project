import 'package:flutter/material.dart';
import '../data_classes.dart';
import '../database_helper.dart';
import 'take_picture.dart';

class FoodDiaryForm extends StatefulWidget {
  const FoodDiaryForm({Key? key}) : super(key: key);

  @override
  State<FoodDiaryForm> createState() => _FoodDiaryFormState();
}

class _FoodDiaryFormState extends State<FoodDiaryForm> {
  late DataBaseHelper handler;
  final _formKey = GlobalKey<FormState>();

  String _imagePath = '';
  String _foodName = '';
  double _calories = 0.0;
  String _comment = '';

  @override
  void initState() {
    super.initState();
    handler = DataBaseHelper.instance;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796b),
        title: const Text('Food Diary Form'),
      ),
      body: Form(
        key: _formKey,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Image Path'),
                readOnly: true,
                controller: TextEditingController(text: _imagePath),
              ),
              ElevatedButton(
                onPressed: () async {
                  // Navigate to TakePictureScreen and await the result
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TakePictureScreen(
                        onPictureConfirmed: (imagePath) {
                          // Handle the captured image path here in FoodDiaryForm
                          setState(() {
                            _imagePath = imagePath;
                          });
                        },
                      ),
                    ),
                  );

                  // You can use imagePath if needed after returning from TakePictureScreen
                },
                child: const Text('Take a Photo'),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Food Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the food name';
                  }
                  return null;
                },
                onSaved: (value) {
                  _foodName = value!;
                },
              ),
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Calories'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the calories';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Invalid calories';
                  }
                  return null;
                },
                onSaved: (value) {
                  _calories = double.parse(value!);
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Comment'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a comment';
                  }
                  return null;
                },
                onSaved: (value) {
                  _comment = value!;
                },
              ),
              const SizedBox(height: 16.0),

              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();

                    final newEntry = FoodDiaryEntry(
                      imagePath: _imagePath,
                      foodName: _foodName,
                      calories: _calories,
                      comment: _comment,
                      entryDateTime: DateTime.now(),
                    );

                    // Insert the new entry into the database
                    await handler.insertFoodEntry(newEntry);

                    // Clear the input fields
                    _imagePath = '';
                    _foodName = '';
                    _calories = 0.0;
                    _comment = '';

                    if (!context.mounted) return;

                    Navigator.pushNamed(context, '/');

                  }
                },
                child: const Text('Add Entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
