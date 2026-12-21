import 'package:flutter/material.dart';
import 'dart:io';
import 'edit_diary.dart';
import '../drawer.dart';
import '../data_classes.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../database_helper.dart';

class FoodDiaryPage extends StatefulWidget {
  const FoodDiaryPage({Key? key}) : super(key: key);

  @override
  State<FoodDiaryPage> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<FoodDiaryPage> {
  late DataBaseHelper handler;
  late List<FoodDiaryEntry> diaryentry = [];
  final List<Widget> _containers = [];

  @override
  void initState() {
    super.initState();
    handler = DataBaseHelper.instance;
    loadData();
  }

  void _logEvent() async {
    try {
      await FirebaseAnalytics.instance.logEvent(
          name:'button_pressed',
          parameters: {'button_id': 'my_button'},
      );
    } catch (e) {
      debugPrint('Analytics event "button_pressed" was not logged: $e');
    }
  }

  Future<void> loadData() async {
    if (_containers.isNotEmpty) {
      _containers.clear();
    }
    diaryentry = await handler.getAllFoodEntries();
    for (var e in diaryentry) {
      _addContainer(e);
    }
    setState(() {});
  }
  void _addContainer(FoodDiaryEntry diaryentry) {
    _containers.add(
      Container(
        color: Colors.black12,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 10,),

            Center(
              child: Image.file(
                File(diaryentry.imagePath),
                width: 200,
                height: 200,
              ),
            ),

            const SizedBox(height: 10,),

            Center(
              child: Text(
                "Food Name: ${diaryentry.foodName}",
              ),
            ),

            const SizedBox(height: 10,),

            Center(
                child: Text(
                    "calories: ${diaryentry.calories}"
                ),
            ),

            const SizedBox(height: 10,),

            Center(
                child: Text(
                    "Date and Time: ${diaryentry.entryDateTime}"
                ),
            ),

            const SizedBox(height: 10,),

            Center(
              child: Text(
                "Comments: ${diaryentry.comment}",
                textAlign: TextAlign.start,
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                ElevatedButton.icon(
                    onPressed: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FoodDiaryEditForm(entry: diaryentry),
                        ),
                      );
                    },

                    label: const Text(""),
                    icon: const Icon(Icons.edit)
                ),

                const SizedBox(width: 10),

                ElevatedButton.icon(
                    onPressed: () {
                      handler.deleteFoodEntry(diaryentry.id!);
                      loadData();
                    },
                    label: const Text(""),
                    icon: const Icon(Icons.delete)),

              ],
            ),

            const Divider(
              color: Colors.blue,
              thickness: 2.0,
              indent: 20.0,
              endIndent: 20.0,
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796b),
        centerTitle: true,
        title: const Text("Food Diary"),
      ),
      drawer: const CustomDrawerContent(),
      body: Column(
        children: [
          const SizedBox(
            height: 20,
          ),

          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SizedBox(
                height: 600,
                child: ListView.builder(
                  itemCount: diaryentry.length,
                  itemBuilder: (context, index) {
                    return _containers[index];
                  },
                ),
              ),
            ),
          ),

          ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/creatediary');
                _logEvent();
              },
              label: const Text("Create new Diary Entry"),
              icon: const Icon(Icons.book))
        ],
      ),
    );
  }
}
