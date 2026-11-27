import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dish.dart';
import '../models/food_category.dart';

class DishService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // snapshots() = LIVE stream. Database badalte hi app khud update ho jayegi.
  Stream<List<Dish>> watchDishes() {
    return _db.collection('dishes').snapshots().map((snap) {
      final list = snap.docs.map((d) => Dish.fromFirestore(d)).toList();
      list.sort((a, b) => b.rating.compareTo(a.rating));
      return list;
    });
  }

  Stream<List<FoodCategory>> watchCategories() {
    return _db
        .collection('categories')
        .orderBy('order')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => FoodCategory.fromFirestore(d)).toList(),
        );
  }
}
