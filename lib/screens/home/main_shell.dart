import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../cart/cart_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

/// Bottom navigation wali main screen: Home, Cart, Orders, Profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Kisi bhi screen se tab badalne ke liye: MainShell.currentTab.value = 0;
  static final ValueNotifier<int> currentTab = ValueNotifier<int>(0);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    MainShell.currentTab.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MainShell.currentTab,
      builder: (context, index, _) {
        final cartCount = context.select<CartProvider, int>(
          (c) => c.totalCount,
        );

        return PopScope(
          // Back dabane par pehle Home tab par jao, phir app band.
          canPop: index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) MainShell.currentTab.value = 0;
          },
          child: Scaffold(
            body: IndexedStack(
              index: index,
              children: const [
                HomeScreen(),
                CartScreen(),
                OrdersScreen(),
                ProfileScreen(),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              indicatorColor: AppColors.primary.withAlpha(40),
              onDestinationSelected: (i) => MainShell.currentTab.value = i,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(
                    Icons.home_rounded,
                    color: AppColors.primary,
                  ),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: cartCount > 0,
                    backgroundColor: AppColors.primary,
                    label: Text('$cartCount'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: cartCount > 0,
                    backgroundColor: AppColors.primary,
                    label: Text('$cartCount'),
                    child: const Icon(
                      Icons.shopping_bag_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  label: 'Cart',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primary,
                  ),
                  label: 'Orders',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(
                    Icons.person_rounded,
                    color: AppColors.primary,
                  ),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
