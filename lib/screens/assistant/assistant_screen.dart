import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/dish.dart';
import '../../providers/cart_provider.dart';
import '../../providers/dish_provider.dart';
import '../../services/assistant_service.dart';
import '../../utils/app_colors.dart';
import '../dish/dish_detail_screen.dart';

class _Msg {
  final String text;
  final bool fromUser;
  final List<Dish> dishes;

  _Msg(this.text, this.fromUser, [this.dishes = const []]);
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _bot = AssistantService();
  final List<_Msg> _msgs = [
    _Msg('Namaste! 👋 Main Swaad Assistant hoon. Batao kya khana hai?', false),
  ];

  static const _chips = [
    'veg dishes',
    'biryani',
    '200 ke andar',
    'sabse sasta',
    'top rated',
    'spicy',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    final dishes = context.read<DishProvider>().dishes;
    final r = _bot.reply(t, dishes);
    setState(() {
      _msgs.add(_Msg(t, true));
      _msgs.add(_Msg(r.text, false, r.dishes));
    });
    _ctrl.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('🤖 Swaad Assistant')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _msgs.length,
              itemBuilder: (context, i) {
                final m = _msgs[i];
                return Column(
                  crossAxisAlignment: m.fromUser
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      decoration: BoxDecoration(
                        color: m.fromUser ? AppColors.primary : theme.cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        m.text,
                        style: TextStyle(
                          color: m.fromUser ? Colors.white : null,
                        ),
                      ),
                    ),
                    for (final d in m.dishes) _dishTile(context, d),
                  ],
                );
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final c in _chips)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(c),
                      onPressed: () => _send(c),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: 'Jaise: veg dishes 300 ke andar',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    onPressed: () => _send(_ctrl.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dishTile(BuildContext context, Dish d) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => DishDetailScreen.open(context, d, 'bot-${d.id}'),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            d.imageUrl,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.restaurant, color: AppColors.primary),
          ),
        ),
        title: Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${d.category}  •  ₹${d.price.toStringAsFixed(0)}'),
        trailing: IconButton(
          icon: const Icon(Icons.add_circle, color: AppColors.primary),
          onPressed: () {
            context.read<CartProvider>().add(d);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('${d.name} cart mein add ho gaya 🛒'),
                  duration: const Duration(seconds: 1),
                ),
              );
          },
        ),
      ),
    );
  }
}
