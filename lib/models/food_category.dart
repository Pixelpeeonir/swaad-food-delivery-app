import 'package:cloud_firestore/cloud_firestore.dart';

class FoodCategory {
  final String id;
  final String name;
  final String emoji;
  final int order;

  const FoodCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.order,
  });

  factory FoodCategory.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return FoodCategory(
      id: doc.id,
      name: data['name'] ?? '',
      emoji: data['emoji'] ?? '\u{1F37D}',
      order: (data['order'] as num?)?.toInt() ?? 0,
    );
  }
}
