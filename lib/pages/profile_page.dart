import 'package:flutter/material.dart';
import '../drawer.dart';
import '../profiledata_class.dart';
import '../profiledatabase_helper.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final DataBaseHelper handler;
  final _formKey = GlobalKey<FormState>();

  String? _name;
  int? _age;
  double? _weight;
  double? _height;
  String _gender = 'Male';

  @override
  void initState() {
    super.initState();
    handler = DataBaseHelper.instance;
    loadData();
  }

  Future<void> loadData() async {
    final profileEntries = await handler.getAllProfileEntries();
    if (profileEntries.isNotEmpty) {
      final profile = profileEntries[0];
      setState(() {
        _name = profile.name;
        _age = profile.age;
        _weight = profile.weight;
        _height = profile.height;
        _gender = profile.gender;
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
        title: const Text("Profile"),
      ),
      drawer: const CustomDrawerContent(),
      body: Form(
        key: _formKey,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
                onSaved: (value) {
                  _name = value!;
                },
              ),
              TextFormField(
                initialValue: _age?.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Age'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your age';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Invalid age';
                  }
                  return null;
                },
                onSaved: (value) {
                  _age = int.parse(value!);
                },
              ),
              TextFormField(
                initialValue: _weight?.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your weight';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Invalid weight';
                  }
                  return null;
                },
                onSaved: (value) {
                  _weight = double.parse(value!);
                },
              ),
              TextFormField(
                initialValue: _height?.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Height (cm)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your height';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Invalid height';
                  }
                  return null;
                },
                onSaved: (value) {
                  _height = double.parse(value!);
                },
              ),
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: const [
                  DropdownMenuItem(value: 'Male', child: Text('Male')),
                  DropdownMenuItem(value: 'Female', child: Text('Female')),
                ],
                onChanged: (value) {
                  _gender = value!;
                },
              ),
              const SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    final profile = ProfileEntry(
                      name: _name!,
                      gender: _gender,
                      age: _age!,
                      height: _height!,
                      weight: _weight!,
                    );
                    await handler.insertProfileEntry(profile);
                    if (!context.mounted) return;
                    Navigator.pushNamed(context, '/');
                  }
                },
                child: const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
