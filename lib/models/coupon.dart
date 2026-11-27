class Coupon {
  final String code;
  final double discountPercent;
  final double minOrder;
  final double maxDiscount;

  const Coupon({
    required this.code,
    required this.discountPercent,
    required this.minOrder,
    this.maxDiscount = 150,
  });

  factory Coupon.fromMap(String id, Map<String, dynamic> data) {
    return Coupon(
      code: id,
      discountPercent: (data['discountPercent'] as num?)?.toDouble() ?? 0,
      minOrder: (data['minOrder'] as num?)?.toDouble() ?? 0,
      maxDiscount: (data['maxDiscount'] as num?)?.toDouble() ?? 150,
    );
  }
}
