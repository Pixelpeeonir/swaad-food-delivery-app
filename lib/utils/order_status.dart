import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Order ke status ke naam, emoji aur rang ek jagah.
class OrderStatus {
  static const List<String> steps = [
    'placed',
    'preparing',
    'out_for_delivery',
    'delivered',
  ];

  static int indexOf(String status) {
    final i = steps.indexOf(status);
    return i < 0 ? 0 : i;
  }

  static String label(String status) {
    switch (status) {
      case 'preparing':
        return 'Ban raha hai';
      case 'out_for_delivery':
        return 'Raaste mein hai';
      case 'delivered':
        return 'Deliver ho gaya';
      default:
        return 'Order mil gaya';
    }
  }

  static String hint(String status) {
    switch (status) {
      case 'preparing':
        return 'Chef tumhara khana bana raha hai';
      case 'out_for_delivery':
        return 'Delivery partner tumhare paas aa raha hai';
      case 'delivered':
        return 'Swaad ka maza lo!';
      default:
        return 'Restaurant ne tumhara order accept kar liya';
    }
  }

  static String emoji(String status) {
    switch (status) {
      case 'preparing':
        return 'ðŸ‘¨â€ðŸ³';
      case 'out_for_delivery':
        return 'ðŸ›µ';
      case 'delivered':
        return 'âœ…';
      default:
        return 'ðŸ§¾';
    }
  }

  static Color color(String status) {
    switch (status) {
      case 'delivered':
        return AppColors.veg;
      case 'out_for_delivery':
        return AppColors.gold;
      default:
        return AppColors.primary;
    }
  }
}
