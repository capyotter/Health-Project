import 'package:flutter/material.dart';
import '../drawer.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FoodListPage extends StatefulWidget {
  const FoodListPage({Key? key}) : super(key: key);

  @override
  State<FoodListPage> createState() => _FoodListPageState();
}

class _FoodListPageState extends State<FoodListPage> {
  List<dynamic> foodItems = [];
  TextEditingController searchController = TextEditingController();
  final String appId = "1e000ae7";
  final String appKey = "6cfb17b788327a957f0e1bbc11918001";
  bool isLoading = false;
  bool initialLoad = true;

  Future<void> fetchData(String query) async {
    setState(() {
      isLoading = true;
    });

    final uri = Uri.https("api.edamam.com", "/api/food-database/v2/parser", {
      "app_id": appId,
      "app_key": appKey,
      "ingr": query,
    });

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        debugPrint('JSON Data: $jsonData');

        final hints = jsonData['hints']; // Access the "hints" array

        setState(() {
          debugPrint('API Response: ${response.body}');
          foodItems = hints; // Assign the "hints" array to foodItems
          isLoading = false;
        });

        // Print the foodItems list to the console
        debugPrint(foodItems.toString());
      } else {
        debugPrint('API request failed with status code: ${response.statusCode}');
        debugPrint('API response body: ${response.body}');
        // Handle the error here, e.g., show an error message to the user
        setState(() {
          isLoading = false;
        });
      }
    } catch (error) {
      debugPrint('Error: $error');
      // Handle the error here, e.g., show an error message to the user
      setState(() {
        isLoading = false;
      });
    }
  }

  void handleSearch() {
    final searchTerm = searchController.text;
    if (searchTerm.isNotEmpty) {
      fetchData(searchTerm);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796b),
        centerTitle: true,
        title: const Text("Food List"),
      ),
      drawer: const CustomDrawerContent(),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Search for food items',
                suffixIcon: IconButton(
                  onPressed: handleSearch,
                  icon: const Icon(Icons.search),
                ),
              ),
            ),
          ),
          if (isLoading)
            const CircularProgressIndicator()
          else if (foodItems.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: foodItems.length,
                itemBuilder: (context, index) {
                  final food = foodItems[index];
                  final foodName = food['food']['label'];
                  final nutrients = food['food']['nutrients'];
                  return ListTile(
                    title: Text(foodName),
                    subtitle: Text('Calories: ${nutrients['ENERC_KCAL']} kcal'),
                    // You can display more nutrient information here
                  );
                },
              ),
            )
          else if (initialLoad)
              const Text('Please enter the food you want to find.')
            else
              const Text('No food items found.'),
        ],
      ),
    );
  }
}
