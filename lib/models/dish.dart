import 'package:cloud_firestore/cloud_firestore.dart';

class Dish {
  final String id;
  final String name;
  final String category;
  final String description;
  final String imageUrl;
  final double price;
  final double rating;
  final int ratingCount;
  final bool isVeg;
  final bool isPopular;
  final bool isAvailable;

  const Dish({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.ratingCount,
    required this.isVeg,
    required this.isPopular,
    required this.isAvailable,
  });

  factory Dish.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Dish(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      isVeg: data['isVeg'] ?? true,
      isPopular: data['isPopular'] ?? false,
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'rating': rating,
      'ratingCount': ratingCount,
      'isVeg': isVeg,
      'isPopular': isPopular,
      'isAvailable': isAvailable,
    };
  }
}
