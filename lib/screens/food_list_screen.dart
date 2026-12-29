import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'food_details_screen.dart';

class FoodListScreen extends StatelessWidget {
  final String category;

  const FoodListScreen({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          category,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.fetchFoods(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No food items found!'));
          }

          final allFoods = snapshot.data!;

          // Google Sheet ke category column ke mutabiq items filter karna
          final filteredList = allFoods.where((food) {
            final itemCategory = (food['category'] ?? '').toString().toLowerCase();
            final targetCategory = category.toLowerCase();
            return itemCategory.contains(targetCategory) || targetCategory.contains(itemCategory);
          }).toList();

          if (filteredList.isEmpty) {
            return Center(child: Text('No items found in $category'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredList.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, index) {
              final food = filteredList[index];

              final String foodName = food['name'] ?? 'Food Item';
              final double foodPrice = double.tryParse(food['price'].toString()) ?? 0.0;
              final String imageUrl = food['imageUrl'] ?? '';

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FoodDetailsScreen(
                        foodName: foodName,
                        price: foodPrice,
                        imageUrl: imageUrl, // Yahan icon ki jagah imageUrl pass kar diya
                      ),
                    ),
                  );
                },
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 80,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: imageUrl.isNotEmpty
                                ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) => const Icon(
                                Icons.restaurant,
                                size: 45,
                                color: Colors.orange,
                              ),
                            )
                                : const Icon(
                              Icons.restaurant,
                              size: 45,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          foodName,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${foodPrice.toInt()}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'View Details',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}