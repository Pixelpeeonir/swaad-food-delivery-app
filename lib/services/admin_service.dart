import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  final CollectionReference<Map<String, dynamic>> _dishes = FirebaseFirestore
      .instance
      .collection('dishes');

  /// Naya dish ho to rating/createdAt bhi set hota hai, edit mein purana rehta hai.
  Future<void> saveDish(
    String id,
    Map<String, dynamic> data, {
    required bool isNew,
  }) {
    final map = Map<String, dynamic>.from(data);
    if (isNew) {
      map['rating'] = 4.0;
      map['ratingCount'] = 0;
      map['createdAt'] = FieldValue.serverTimestamp();
    }
    return _dishes.doc(id).set(map, SetOptions(merge: true));
  }

  Future<void> setAvailable(String id, bool value) {
    return _dishes.doc(id).update({'isAvailable': value});
  }

  Future<void> deleteDish(String id) {
    return _dishes.doc(id).delete();
  }
}
