import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dish_provider.dart';
import '../../providers/user_data_provider.dart';
import '../../widgets/dish_card.dart';
import '../../widgets/fade_slide.dart';
import '../home/main_shell.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favIds = context.watch<UserDataProvider>().favourites;
    final dishes = context
        .watch<DishProvider>()
        .dishes
        .where((d) => favIds.contains(d.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Meri favourites')),
      body: dishes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: FadeSlide(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('💔', style: TextStyle(fontSize: 72)),
                      const SizedBox(height: 12),
                      Text(
                        'Abhi koi favourite nahi',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Dish ke heart ko dabao, yahan aa jayegi',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          MainShell.currentTab.value = 0;
                          Navigator.of(context).pop();
                        },
                        child: const Text('Menu dekho'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              itemCount: dishes.length,
              itemBuilder: (context, i) => DishCard(
                key: ValueKey('fav-${dishes[i].id}'),
                dish: dishes[i],
                index: i,
                heroPrefix: 'fav',
              ),
            ),
    );
  }
}
