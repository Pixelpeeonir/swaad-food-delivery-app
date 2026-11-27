import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../utils/order_status.dart';
import '../../widgets/fade_slide.dart';
import 'order_info_cards.dart';
import 'step_row.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final OrderService _service = OrderService();
  late final Stream<OrderModel?> _stream =
      _service.watchOrder(widget.orderId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order tracking')),
      body: StreamBuilder<OrderModel?>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Order load nahi ho paya'));
          }
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final order = snap.data;
          if (order == null) {
            return const Center(child: Text('Ye order mila nahi'));
          }
          return _buildBody(context, order);
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final current = OrderStatus.indexOf(order.status);
    final color = OrderStatus.color(order.status);
    final done = order.status == 'delivered';

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        FadeSlide(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withAlpha(190)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Text(
                    OrderStatus.emoji(order.status),
                    key: ValueKey(order.status),
                    style: const TextStyle(fontSize: 48),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        OrderStatus.label(order.status),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        OrderStatus.hint(order.status),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.white.withAlpha(230)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        FadeSlide(
          delayMs: 120,
          child: infoCard(
            context,
            child: Column(
              children: [
                for (int i = 0; i < OrderStatus.steps.length; i++)
                  StepRow(
                    status: OrderStatus.steps[i],
                    isDone: i < current || done,
                    isCurrent: i == current && !done,
                    isLast: i == OrderStatus.steps.length - 1,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        FadeSlide(delayMs: 220, child: BillCard(order: order)),
        const SizedBox(height: 18),
        FadeSlide(delayMs: 320, child: AddressCard(order: order)),
      ],
    );
  }
}
