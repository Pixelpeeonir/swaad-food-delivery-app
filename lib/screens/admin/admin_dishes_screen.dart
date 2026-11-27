import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dish_provider.dart';
import '../../services/admin_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/dish_card.dart';
import 'dish_form_screen.dart';

class AdminDishesScreen extends StatelessWidget {
  const AdminDishesScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    String id,
    String name,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dish delete karein?'),
        content: Text('"$name" hamesha ke liye hat jayegi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Nahi'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Haan, delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await AdminService().deleteDish(id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Dish delete ho gayi')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Delete nahi hua: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dishes = [...context.watch<DishProvider>().dishes]
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: Text('Dishes (${dishes.length})')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const DishFormScreen())),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Naya dish'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        itemCount: dishes.length,
        itemBuilder: (context, i) {
          final d = dishes[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: DishImage(url: d.imageUrl),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${d.category}  •  ₹${d.price.toStringAsFixed(0)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: d.isAvailable,
                    onChanged: (v) => AdminService().setAvailable(d.id, v),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DishFormScreen(dish: d),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.nonVeg,
                    ),
                    onPressed: () => _confirmDelete(context, d.id, d.name),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
