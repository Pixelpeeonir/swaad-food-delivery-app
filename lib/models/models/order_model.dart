import 'package:cloud_firestore/cloud_firestore.dart';


class OrderItem {
  final String dishId;
  final String name;
  final double price;
  final int quantity;
  final bool isVeg;

  const OrderItem({
    required this.dishId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.isVeg,
  });

  Map<String, dynamic> toMap() => {
    'dishId': dishId,
    'name': name,
    'price': price,
    'quantity': quantity,
    'isVeg': isVeg,
  };

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
    dishId: m['dishId'] ?? '',
    name: m['name'] ?? '',
    price: (m['price'] as num?)?.toDouble() ?? 0,
    quantity: (m['quantity'] as num?)?.toInt() ?? 1,
    isVeg: m['isVeg'] ?? true,
  );
}

class OrderModel {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double gst;
  final double discount;
  final double total;
  final String status;
  final String paymentMethod;
  final Map<String, dynamic> address;
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.gst,
    required this.discount,
    required this.total,
    required this.status,
    required this.paymentMethod,
    required this.address,
    this.createdAt,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return OrderModel(
      id: doc.id,
      userId: m['userId'] ?? '',
      items: ((m['items'] as List?) ?? [])
          .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      subtotal: (m['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (m['deliveryFee'] as num?)?.toDouble() ?? 0,
      gst: (m['gst'] as num?)?.toDouble() ?? 0,
      discount: (m['discount'] as num?)?.toDouble() ?? 0,
      total: (m['total'] as num?)?.toDouble() ?? 0,
      status: m['status'] ?? 'placed',
      paymentMethod: m['paymentMethod'] ?? 'cod',
      address: Map<String, dynamic>.from((m['address'] as Map?) ?? {}),
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
