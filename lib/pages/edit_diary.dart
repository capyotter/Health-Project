import 'package:flutter/material.dart';
import '../data_classes.dart';
import '../database_helper.dart';
import 'take_picture.dart';

class FoodDiaryEditForm extends StatefulWidget {
  final FoodDiaryEntry entry;

  const FoodDiaryEditForm({super.key, required this.entry});

  @override
  State<FoodDiaryEditForm> createState() => _FoodDiaryEditFormState();
}

class _FoodDiaryEditFormState extends State<FoodDiaryEditForm> {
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
    _imagePath = widget.entry.imagePath;
    _foodName = widget.entry.foodName;
    _calories = widget.entry.calories;
    _comment = widget.entry.comment;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Food Diary Entry'),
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
                initialValue: _foodName,
                onSaved: (value) {
                  _foodName = value!;
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Calories'),
                keyboardType: TextInputType.number,
                initialValue: _calories.toString(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter calories';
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
                initialValue: _comment,
                onSaved: (value) {
                  _comment = value!;
                },
              ),
              const SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    // Preserve the original entryDateTime
                    final updatedEntry = FoodDiaryEntry(
                      id: widget.entry.id,
                      imagePath: _imagePath,
                      foodName: _foodName,
                      calories: _calories,
                      entryDateTime: widget.entry.entryDateTime,
                      comment: _comment,
                    );
                    await handler.updateFoodEntry(widget.entry.id!, updatedEntry);

                    if (!context.mounted) return;

                    Navigator.pushNamed(context, '/');
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
