import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/seed_data.dart';

class SeedService {
  SeedService._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // "Paneer Butter Masala" -> "paneer_butter_masala"
  static String _slug(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  static Future<void> seedAll() async {
    final batch = _db.batch();

    // 1) Purana data hatao
    for (final col in ['categories', 'dishes']) {
      final old = await _db.collection(col).get();
      for (final doc in old.docs) {
        batch.delete(doc.reference);
      }
    }

    // 2) Naya data daalo
    for (final cat in seedCategories) {
      final ref = _db.collection('categories').doc(_slug(cat['name']));
      batch.set(ref, cat);
    }

    for (final dish in seedDishes) {
      final String name = dish['name'];
      final ref = _db.collection('dishes').doc(_slug(name));
      batch.set(ref, {
        ...dish,
        'ratingCount': 80 + (name.length * 13),
        'isAvailable': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }
}