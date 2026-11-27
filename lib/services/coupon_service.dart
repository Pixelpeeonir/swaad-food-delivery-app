import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/coupon.dart';

class CouponService {
  /// Firestore mein coupon na mile to ye built-in coupons chalte hain.
  static const Map<String, Coupon> _defaults = {
    'SWAAD50': Coupon(
      code: 'SWAAD50',
      discountPercent: 50,
      minOrder: 249,
      maxDiscount: 120,
    ),
    'COFFEE20': Coupon(
      code: 'COFFEE20',
      discountPercent: 20,
      minOrder: 99,
      maxDiscount: 80,
    ),
  };

  Future<Coupon?> find(String code) async {
    final id = code.trim().toUpperCase();
    if (id.isEmpty) return null;

    try {
      final snap =
          await FirebaseFirestore.instance.collection('coupons').doc(id).get();
      final data = snap.data();
      if (snap.exists && data != null) {
        return Coupon.fromMap(id, data);
      }
    } catch (_) {
      // Internet / rules ki dikkat ho to built-in coupons par chale jao.
    }
    return _defaults[id];
  }
}
