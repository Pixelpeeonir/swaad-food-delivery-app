import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../models/dish.dart';
import '../../models/food_category.dart';
import '../../providers/dish_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_data_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/dish_card.dart';
import '../../widgets/offer_banner.dart';
import '../../widgets/trending_card.dart';
import '../assistant/assistant_screen.dart';
import '../profile/addresses_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedCategory; // null = koi filter nahi
  String _query = '';
  bool _seeding = false;

  List<Dish> _filtered(List<Dish> all) {
    final String q = _query.toLowerCase().trim();
    return all.where((d) {
      if (!d.isAvailable) return false;
      if (_selectedCategory != null && d.category != _selectedCategory) {
        return false;
      }
      if (q.isNotEmpty) return d.name.toLowerCase().contains(q);
      if (_selectedCategory == null) return d.isPopular;
      return true;
    }).toList();
  }

  List<Dish> _trending(List<Dish> all) {
    final list = all.where((d) => d.isAvailable).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return list.take(6).toList();
  }

  String get _sectionTitle {
    if (_query.trim().isNotEmpty) return 'Search results';
    return _selectedCategory ?? 'Popular Dishes';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final dishProvider = context.watch<DishProvider>();
    final address = context.watch<UserDataProvider>().defaultAddress;
    final dishes = _filtered(dishProvider.dishes);
    final trending = _trending(dishProvider.dishes);
    final bool showTrending =
        _query.trim().isEmpty &&
        _selectedCategory == null &&
        trending.isNotEmpty;

    final String addressTitle = address == null
        ? 'Address jodo'
        : address.label;
    final String addressLine = address == null
        ? 'Delivery address chuno'
        : address.fullAddress;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        tooltip: 'Swaad Assistant',
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AssistantScreen())),
        child: const Icon(Icons.smart_toy_rounded),
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ---------- Header ----------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AddressesScreen(),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Deliver to  $addressTitle',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              addressLine,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.read<ThemeProvider>().toggle(),
                      icon: Icon(
                        themeProvider.isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.notifications_none_rounded),
                    ),
                  ],
                ),
              ),
            ),

            // ---------- Greeting ----------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Aaj kya khaane ka\nmann hai? ',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const TextSpan(text: '😋'),
                    ],
                  ),
                ),
              ),
            ),

            // ---------- Search ----------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Pizza, biryani, dosa...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (dishProvider.isLoading)
              SliverToBoxAdapter(child: _buildSkeleton(context))
            else if (dishProvider.error != null)
              SliverToBoxAdapter(child: _buildError(context, dishProvider))
            else if (dishProvider.dishes.isEmpty)
              SliverToBoxAdapter(child: _buildSeedPrompt(context, dishProvider))
            else ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: OfferBanner(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                  child: Text('Categories', style: theme.textTheme.titleLarge),
                ),
              ),
              SliverToBoxAdapter(
                child: _buildCategories(context, dishProvider.categories),
              ),
              if (showTrending) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                    child: Text(
                      'Trending now 🔥',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 270,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: trending.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 16),
                      itemBuilder: (context, i) => TrendingCard(
                        key: ValueKey('trend-${trending[i].id}'),
                        dish: trending[i],
                        rank: i + 1,
                      ),
                    ),
                  ),
                ),
              ],
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                  child: Text(_sectionTitle, style: theme.textTheme.titleLarge),
                ),
              ),
              if (dishes.isEmpty)
                SliverToBoxAdapter(child: _buildEmpty(context))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => DishCard(
                        key: ValueKey(dishes[i].id),
                        dish: dishes[i],
                        index: i,
                      ),
                      childCount: dishes.length,
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                  child: Column(
                    children: [
                      Text('Swaad v1.0', style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        'Founder: Er. Saloni Verma',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategories(BuildContext context, List<FoodCategory> cats) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: 98,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: cats.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, i) {
          final cat = cats[i];
          final bool selected = _selectedCategory == cat.name;
          return GestureDetector(
            onTap: () => setState(() {
              _selectedCategory = selected ? null : cat.name;
            }),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 62,
                  height: 62,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : (isDark ? AppColors.darkCard : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: selected
                            ? AppColors.primary.withAlpha(100)
                            : Colors.black.withAlpha(15),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Text(cat.emoji, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(height: 8),
                Text(
                  cat.name,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.primary : null,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      child: Column(
        children: [
          const Text('🍽️', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 12),
          Text(
            'Koi dish nahi mili',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Kuch aur search karke dekho',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, DishProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 30),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 64,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Kuch gadbad ho gayi',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Data load nahi ho paya. Internet aur Firestore rules check karo.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: provider.retry,
            child: const Text('Dobara try karo'),
          ),
        ],
      ),
    );
  }

  Widget _buildSeedPrompt(BuildContext context, DishProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 30),
      child: Column(
        children: [
          const Text('🍳', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'Database abhi khali hai',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            '9 categories aur 66 dishes ek click mein daal do.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _seeding
                ? null
                : () async {
                    setState(() => _seeding = true);
                    try {
                      await provider.seed();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Seed fail hua: $e')),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _seeding = false);
                    }
                  },
            icon: _seeding
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.cloud_upload_outlined),
            label: Text(_seeding ? 'Daal raha hai...' : 'Dummy data daalo'),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    Widget box(double h, {double? w, double r = 18}) => Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r),
      ),
    );

    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
      highlightColor: isDark ? Colors.grey.shade700 : Colors.grey.shade100,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            box(150, r: 24),
            const SizedBox(height: 24),
            Row(
              children: List.generate(
                4,
                (_) => Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: box(62, w: 62, r: 20),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: box(200)),
                const SizedBox(width: 16),
                Expanded(child: box(200)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
