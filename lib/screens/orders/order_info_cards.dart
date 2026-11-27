import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_theme.dart';

Widget infoCard(BuildContext context, {required Widget child}) {
  final theme = Theme.of(context);
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(20),
      boxShadow: AppTheme.softShadow(context),
    ),
    child: child,
  );
}

Widget _line(String label, double value) {
  final neg = value < 0;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          '${neg ? '- ' : ''}₹${value.abs().toStringAsFixed(2)}',
          style: neg ? const TextStyle(color: AppColors.veg) : null,
        ),
      ],
    ),
  );
}

class BillCard extends StatelessWidget {
  final OrderModel order;

  const BillCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return infoCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order #${order.id.substring(0, 6).toUpperCase()}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (final i in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${i.quantity} x ${i.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text('₹${(i.price * i.quantity).toStringAsFixed(0)}'),
                ],
              ),
            ),
          const Divider(height: 22),
          _line('Item total', order.subtotal),
          if (order.discount > 0) _line('Discount', -order.discount),
          _line('Delivery', order.deliveryFee),
          _line('GST (5%)', order.gst),
          const Divider(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '₹${order.total.toStringAsFixed(2)}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AddressCard extends StatelessWidget {
  final OrderModel order;

  const AddressCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return infoCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Delivery address',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${order.address['name'] ?? ''}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text('${order.address['fullAddress'] ?? ''}'),
          Text('Pincode: ${order.address['pincode'] ?? ''}'),
          Text('Phone: ${order.address['phone'] ?? ''}'),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.payments_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                order.paymentMethod == 'cod'
                    ? 'Cash on Delivery'
                    : 'Online payment',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
