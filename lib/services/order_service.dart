import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item.dart';
import '../models/order_model.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Order save karta hai aur order ki ID wapas deta hai.
  Future<String> placeOrder({
    required String userId,
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double gst,
    required double discount,
    required double total,
    required String paymentMethod,
    required Map<String, dynamic> address,
    String? couponCode,
    String? paymentId,
  }) async {
    final ref = _db.collection('orders').doc();
    await ref.set({
      'userId': userId,
      'items': items
          .map(
            (i) => {
              'dishId': i.dish.id,
              'name': i.dish.name,
              'price': i.dish.price,
              'quantity': i.quantity,
              'isVeg': i.dish.isVeg,
            },
          )
          .toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'gst': gst,
      'discount': discount,
      'total': total,
      'status': 'placed',
      'paymentMethod': paymentMethod,
      'paymentId': paymentId,
      'paymentStatus': paymentMethod == 'cod' ? 'pending' : 'paid',
      'address': address,
      'coupon': couponCode,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  static List<OrderModel> _sorted(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map(OrderModel.fromFirestore).toList();
    list.sort((a, b) {
      final x = a.createdAt ?? DateTime.now();
      final y = b.createdAt ?? DateTime.now();
      return y.compareTo(x);
    });
    return list;
  }

  /// Is user ke saare orders, naya sabse upar. Live update hota rehta hai.
  Stream<List<OrderModel>> watchUserOrders(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(_sorted);
  }

  /// Admin ke liye: sabke orders.
  Stream<List<OrderModel>> watchAllOrders() {
    return _db.collection('orders').snapshots().map(_sorted);
  }

  /// Ek order ko live dekhne ke liye.
  Stream<OrderModel?> watchOrder(String orderId) {
    return _db
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((d) => d.exists ? OrderModel.fromFirestore(d) : null);
  }

  Future<void> updateStatus(String orderId, String status) {
    return _db.collection('orders').doc(orderId).update({'status': status});
  }
}
