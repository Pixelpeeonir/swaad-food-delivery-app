import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cart_item.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_theme.dart';
import '../../widgets/dish_card.dart';
import '../../widgets/fade_slide.dart';
import '../checkout/checkout_screen.dart';
import '../home/main_shell.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final cart = context.read<CartProvider>();

    final error = await cart.applyCoupon(_couponCtrl.text);
    if (!mounted) return;

    if (error != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    } else {
      _couponCtrl.clear();
    }
  }

  Future<void> _confirmClear() async {
    final cart = context.read<CartProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cart khali karein?'),
        content: const Text('Saare items hata diye jayenge.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Nahi'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Haan, khali karo'),
          ),
        ],
      ),
    );
    if (ok == true) cart.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      body: SafeArea(
        child: cart.isEmpty ? _buildEmpty(context) : _buildFilled(context, cart),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: FadeSlide(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🛒', style: TextStyle(fontSize: 84)),
              const SizedBox(height: 16),
              Text('Cart abhi khali hai', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Kuch tasty add karo, bhookh lagi hogi na 😋',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => MainShell.currentTab.value = 0,
                child: const Text('Menu dekho'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilled(BuildContext context, CartProvider cart) {
    final theme = Theme.of(context);
    final items = cart.items;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text('Mera Cart', style: theme.textTheme.headlineSmall),
              ),
              TextButton(
                onPressed: _confirmClear,
                child: const Text('Sab hatao'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              _buildDeliveryProgress(context, cart),
              const SizedBox(height: 16),
              for (int i = 0; i < items.length; i++)
                FadeSlide(
                  key: ValueKey('fade-${items[i].dish.id}'),
                  delayMs: 60 * i,
                  child: _buildItem(context, cart, items[i]),
                ),
              const SizedBox(height: 8),
              _buildCoupon(context, cart),
              const SizedBox(height: 20),
              _buildBill(context, cart),
            ],
          ),
        ),
        _buildCheckoutBar(context, cart),
      ],
    );
  }

  Widget _buildDeliveryProgress(BuildContext context, CartProvider cart) {
    final theme = Theme.of(context);
    final remaining = CartProvider.freeDeliveryAbove - cart.subtotal;
    final unlocked = remaining <= 0;
    final progress =
        (cart.subtotal / CartProvider.freeDeliveryAbove).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (unlocked ? AppColors.veg : AppColors.primary).withAlpha(25),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            unlocked
                ? '🎉 Free delivery mil gayi!'
                : '🛵 ₹${remaining.toStringAsFixed(0)} aur add karo, delivery FREE!',
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: unlocked ? AppColors.veg : AppColors.primary,
                backgroundColor: Colors.black.withAlpha(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(BuildContext context, CartProvider cart, CartItem item) {
    final theme = Theme.of(context);
    final dish = item.dish;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: ValueKey('dismiss-${dish.id}'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => cart.remove(dish.id),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: AppColors.nonVeg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppTheme.softShadow(context),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: DishImage(url: dish.imageUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        VegBadge(dish.isVeg),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            dish.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            '₹${item.total.toStringAsFixed(0)}',
                            key: ValueKey(item.total),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        _buildStepper(context, cart, item),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper(BuildContext context, CartProvider cart, CartItem item) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => cart.decrement(item.dish.id),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.remove_rounded,
                  size: 18, color: AppColors.primary),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: SizedBox(
              key: ValueKey(item.quantity),
              width: 26,
              child: Text(
                '${item.quantity}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              if (item.quantity < 20) cart.increment(item.dish.id);
            },
            child: const Padding(
              padding: EdgeInsets.all(6),
              child:
                  Icon(Icons.add_rounded, size: 18, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoupon(BuildContext context, CartProvider cart) {
    final theme = Theme.of(context);
    final coupon = cart.coupon;

    if (coupon != null) {
      final inactive = cart.couponInactive;
      final color = inactive ? AppColors.warning : AppColors.veg;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(120)),
        ),
        child: Row(
          children: [
            Icon(Icons.local_offer_rounded, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${coupon.code} lag gaya',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    inactive
                        ? 'Kam se kam ₹${coupon.minOrder.toStringAsFixed(0)} ka order chahiye'
                        : 'Tumne ₹${cart.discount.toStringAsFixed(0)} bachaye 🎉',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: cart.removeCoupon,
              child: const Text('Hatao'),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _couponCtrl,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _applyCoupon(),
            decoration: const InputDecoration(
              hintText: 'Coupon code (jaise SWAAD50)',
              prefixIcon: Icon(Icons.local_offer_outlined),
            ),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(90, 52)),
          onPressed: cart.couponLoading ? null : _applyCoupon,
          child: cart.couponLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : const Text('Apply'),
        ),
      ],
    );
  }

  Widget _buildBill(BuildContext context, CartProvider cart) {
    final theme = Theme.of(context);
    final freeDelivery = cart.deliveryFee == 0;

    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              value,
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bill details',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          row('Item total', Text('₹${cart.subtotal.toStringAsFixed(2)}')),
          if (cart.discount > 0)
            row(
              'Coupon discount',
              Text(
                '- ₹${cart.discount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.veg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          row(
            'Delivery fee',
            freeDelivery
                ? Row(
                    children: [
                      Text(
                        '₹${CartProvider.deliveryCharge.toStringAsFixed(0)}',
                        style: const TextStyle(
                            decoration: TextDecoration.lineThrough),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'FREE',
                        style: TextStyle(
                          color: AppColors.veg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                : Text('₹${cart.deliveryFee.toStringAsFixed(2)}'),
          ),
          row('GST (5%)', Text('₹${cart.gst.toStringAsFixed(2)}')),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('To pay',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: anim,
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Text(
                  '₹${cart.total.toStringAsFixed(2)}',
                  key: ValueKey(cart.total.toStringAsFixed(2)),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutBar(BuildContext context, CartProvider cart) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${cart.totalCount} items', style: theme.textTheme.bodySmall),
              Text(
                '₹${cart.total.toStringAsFixed(0)}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CheckoutScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Checkout'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

