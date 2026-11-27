import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/coupon.dart';
import '../models/dish.dart';
import '../services/coupon_service.dart';

class CartProvider extends ChangeNotifier {
  static const double gstRate = 0.05;
  static const double freeDeliveryAbove = 299;
  static const double deliveryCharge = 40;

  final CouponService _couponService = CouponService();

  // dish id -> CartItem
  final Map<String, CartItem> _items = {};
  Coupon? _coupon;
  bool _couponLoading = false;

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;
  Coupon? get coupon => _coupon;
  bool get couponLoading => _couponLoading;

  /// Badge ke liye: saare items ki quantity ka jod.
  int get totalCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (sum, item) => sum + item.total);

  /// Coupon laga hai lekin cart chhota hone se kaam nahi kar raha.
  bool get couponInactive {
    final c = _coupon;
    return c != null && subtotal < c.minOrder;
  }

  double get discount {
    final c = _coupon;
    if (c == null || subtotal < c.minOrder) return 0;
    final d = subtotal * c.discountPercent / 100;
    return d > c.maxDiscount ? c.maxDiscount : d;
  }

  double get deliveryFee {
    if (_items.isEmpty) return 0;
    return subtotal >= freeDeliveryAbove ? 0 : deliveryCharge;
  }

  double get gst => (subtotal - discount) * gstRate;

  double get total => subtotal - discount + deliveryFee + gst;

  int quantityOf(String dishId) => _items[dishId]?.quantity ?? 0;

  void add(Dish dish, {int quantity = 1}) {
    final existing = _items[dish.id];
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _items[dish.id] = CartItem(dish: dish, quantity: quantity);
    }
    notifyListeners();
  }

  void increment(String dishId) {
    final item = _items[dishId];
    if (item == null) return;
    item.quantity++;
    notifyListeners();
  }

  void decrement(String dishId) {
    final item = _items[dishId];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(dishId);
    } else {
      item.quantity--;
    }
    notifyListeners();
  }

  void remove(String dishId) {
    _items.remove(dishId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _coupon = null;
    notifyListeners();
  }

  /// null = coupon lag gaya, warna error ka message.
  Future<String?> applyCoupon(String code) async {
    if (code.trim().isEmpty) return 'Coupon code likho';

    _couponLoading = true;
    notifyListeners();

    try {
      final found = await _couponService.find(code);
      if (found == null) return 'Ye coupon code sahi nahi hai';
      if (subtotal < found.minOrder) {
        return 'Is coupon ke liye kam se kam ₹${found.minOrder.toStringAsFixed(0)} ka order chahiye';
      }
      _coupon = found;
      return null;
    } finally {
      _couponLoading = false;
      notifyListeners();
    }
  }

  void removeCoupon() {
    _coupon = null;
    notifyListeners();
  }
}
