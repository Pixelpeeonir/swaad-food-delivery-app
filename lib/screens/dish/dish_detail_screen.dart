import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/dish.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/fade_slide.dart';

class DishDetailScreen extends StatefulWidget {
  final Dish dish;

  /// Card ki photo ka Hero tag, jaise 'grid-paneer_butter_masala'.
  final String heroTag;

  const DishDetailScreen({
    super.key,
    required this.dish,
    required this.heroTag,
  });

  /// Smooth fade ke saath screen kholne ka helper.
  static Future<void> open(BuildContext context, Dish dish, String heroTag) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) =>
            DishDetailScreen(dish: dish, heroTag: heroTag),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<DishDetailScreen> createState() => _DishDetailScreenState();
}

class _DishDetailScreenState extends State<DishDetailScreen> {
  int _qty = 1;

  void _addToCart() {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final cart = context.read<CartProvider>();

    cart.add(widget.dish, quantity: _qty);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text('$_qty x ${widget.dish.name} cart mein add ho gaya 🛒'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dish = widget.dish;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final softColor = isDark ? AppColors.darkTextSoft : AppColors.lightTextSoft;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final imageHeight = MediaQuery.of(context).size.height * 0.42;
    final totalPrice = dish.price * _qty;

    return Scaffold(
      body: Stack(
        children: [
          // Badi photo (Hero)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: imageHeight + 30,
            child: Hero(
              tag: widget.heroTag,
              child: CachedNetworkImage(
                imageUrl: dish.imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: cardColor),
                errorWidget: (_, _, _) => Container(
                  color: cardColor,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.restaurant_rounded,
                    size: 64,
                    color: softColor,
                  ),
                ),
              ),
            ),
          ),

          // Neeche ki rounded sheet
          Positioned.fill(
            top: imageHeight,
            child: Container(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlide(
                      delayMs: 100,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              dish.name,
                              style: textTheme.headlineSmall,
                            ),
                          ),
                          const SizedBox(width: 12),
                          _VegTag(isVeg: dish.isVeg),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlide(
                      delayMs: 200,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.gold,
                            size: 22,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            dish.rating.toStringAsFixed(1),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '(${dish.ratingCount} ratings)',
                            style: textTheme.bodySmall?.copyWith(
                              color: softColor,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(30),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              dish.category,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    FadeSlide(
                      delayMs: 300,
                      child: Text(
                        'Description',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeSlide(
                      delayMs: 350,
                      child: Text(
                        dish.description,
                        style: textTheme.bodyMedium?.copyWith(
                          color: softColor,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FadeSlide(
                      delayMs: 450,
                      child: Row(
                        children: [
                          Text(
                            'Quantity',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          _QtySelector(
                            qty: _qty,
                            onMinus: () {
                              if (_qty > 1) setState(() => _qty--);
                            },
                            onPlus: () {
                              if (_qty < 20) setState(() => _qty++);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Back button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CircleAvatar(
                backgroundColor: Colors.black.withAlpha(110),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),

          // Neeche ka Add to cart bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                24,
                14,
                24,
                14 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: cardColor,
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
                      Text(
                        'Total',
                        style: textTheme.bodySmall?.copyWith(color: softColor),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Text(
                          '₹${totalPrice.toStringAsFixed(0)}',
                          key: ValueKey(totalPrice),
                          style: textTheme.headlineSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: dish.isAvailable ? _addToCart : null,
                        icon: const Icon(Icons.shopping_bag_rounded),
                        label: Text(
                          dish.isAvailable
                              ? 'Add to cart'
                              : 'Abhi available nahi',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VegTag extends StatelessWidget {
  final bool isVeg;

  const _VegTag({required this.isVeg});

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? AppColors.veg : AppColors.nonVeg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 6),
          Text(
            isVeg ? 'Veg' : 'Non-Veg',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _QtySelector extends StatelessWidget {
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QtySelector({
    required this.qty,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(25),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_rounded),
            color: AppColors.primary,
            onPressed: onMinus,
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: SizedBox(
              key: ValueKey(qty),
              width: 32,
              child: Text(
                '$qty',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            color: AppColors.primary,
            onPressed: onPlus,
          ),
        ],
      ),
    );
  }
}
