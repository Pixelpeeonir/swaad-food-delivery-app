import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/order_status.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = OrderService();

    return Scaffold(
      appBar: AppBar(title: const Text('Saare orders')),
      body: StreamBuilder<List<OrderModel>>(
        stream: service.watchAllOrders(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Orders load nahi hue: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snap.data!;
          if (orders.isEmpty) {
            return const Center(child: Text('Abhi koi order nahi'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, i) =>
                _AdminOrderCard(order: orders[i], service: service),
          );
        },
      ),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  final OrderModel order;
  final OrderService service;

  const _AdminOrderCard({required this.order, required this.service});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = OrderStatus.color(order.status);
    final date = order.createdAt == null
        ? 'Abhi abhi'
        : DateFormat('d MMM, h:mm a').format(order.createdAt!);
    final items = order.items
        .map((e) => '${e.quantity} x ${e.name}')
        .join(', ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${order.id.substring(0, 6).toUpperCase()}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '₹${order.total.toStringAsFixed(0)}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Text(date, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(items, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Text(
              '${order.address['name'] ?? ''}  |  ${order.address['phone'] ?? ''}',
              style: theme.textTheme.bodySmall,
            ),
            Text(
              '${order.address['fullAddress'] ?? ''}, ${order.address['pincode'] ?? ''}',
              style: theme.textTheme.bodySmall,
            ),
            Text(
              order.paymentMethod == 'cod'
                  ? 'Cash on Delivery'
                  : 'Online (paid)',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('Status: ', style: theme.textTheme.bodyMedium),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withAlpha(35),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: DropdownButton<String>(
                    value: OrderStatus.steps.contains(order.status)
                        ? order.status
                        : 'placed',
                    underline: const SizedBox(),
                    isDense: true,
                    items: [
                      for (final s in OrderStatus.steps)
                        DropdownMenuItem(
                          value: s,
                          child: Text(
                            '${OrderStatus.emoji(s)} ${OrderStatus.label(s)}',
                          ),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) service.updateStatus(order.id, v);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
