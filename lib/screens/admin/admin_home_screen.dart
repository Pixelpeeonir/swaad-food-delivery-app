import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import 'admin_dishes_screen.dart';
import 'admin_orders_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String title, String sub, VoidCallback onTap) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Icon(icon, color: AppColors.primary, size: 32),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(sub),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          tile(
            Icons.restaurant_menu_rounded,
            'Dishes manage karo',
            'Add, edit, delete, available on/off',
            () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminDishesScreen()),
            ),
          ),
          tile(
            Icons.receipt_long_rounded,
            'Orders manage karo',
            'Saare orders dekho, status badlo',
            () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminOrdersScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
