import 'package:flutter/material.dart';
import 'food_details_screen.dart'; // Import FoodDetailsScreen

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  final List<Map<String, dynamic>> favorites = const [
    {
      'name': 'Cheese Pizza',
      'priceText': '₹249',
      'priceVal': 249.0,
      'icon': Icons.local_pizza,
      'imageUrl': 'https://images.unsplash.com/photo-1534308983496-4fabb1a015ee',
    },
    {
      'name': 'Classic Burger',
      'priceText': '₹199',
      'priceVal': 199.0,
      'icon': Icons.lunch_dining,
      'imageUrl': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd',
    },
    {
      'name': 'Chocolate Cake',
      'priceText': '₹149',
      'priceVal': 149.0,
      'icon': Icons.cake,
      'imageUrl': 'https://images.unsplash.com/photo-1578985545062-69928b1d9587',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Favorites ❤️',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: favorites.length,
        itemBuilder: (context, index) {
          final food = favorites[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FoodDetailsScreen(
                    foodName: food['name'] as String,
                    price: food['priceVal'] as double,
                    imageUrl: food['imageUrl'] as String,
                  ),
                ),
              );
            },
            child: Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    food['icon'] as IconData,
                    color: Colors.orange,
                    size: 32,
                  ),
                ),
                title: Text(
                  food['name'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  food['priceText'] as String,
                  style: const TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: const Icon(
                  Icons.favorite,
                  color: Colors.red,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}