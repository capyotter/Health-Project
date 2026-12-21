import 'package:flutter/material.dart';

class CustomDrawerContent extends StatelessWidget {
  const CustomDrawerContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          const SizedBox(
            height: 160,
            child: DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFF00796b),
              ),
              child: Text(
                'Your Food Diary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pushNamed(context, "/");
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pushNamed(context, "/profile");
            },
          ),
          ListTile(
            leading: const Icon(Icons.calculate),
            title: const Text('BMI Calculator'),
            onTap: () {
              Navigator.pushNamed(context, "/bmicalculator");
            },
          ),
          ListTile(
            leading: const Icon(Icons.calculate),
            title: const Text('Calorie Calculator'),
            onTap: () {
              Navigator.pushNamed(context, "/caloriecalculator");
            },
          ),
          ListTile(
            leading: const Icon(Icons.fastfood),
            title: const Text('Food List'),
            onTap: () {
              Navigator.pushNamed(context, "/foodlist");
            },
          ),
        ],
      ),
    );
  }
}
