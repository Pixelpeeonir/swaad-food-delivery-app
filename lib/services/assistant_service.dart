import '../models/dish.dart';

class AssistantReply {
  final String text;
  final List<Dish> dishes;

  const AssistantReply(this.text, [this.dishes = const []]);
}

/// Bina internet/AI ke: keywords samajhkar menu se dishes dhundta hai.
class AssistantService {
  static const _greetings = ['hi', 'hello', 'hey', 'namaste', 'hii'];

  AssistantReply reply(String input, List<Dish> all) {
    final q = input.toLowerCase().trim();
    final menu = all.where((d) => d.isAvailable).toList();

    if (q.isEmpty) {
      return const AssistantReply(
        'Kuch likho, jaise "veg dishes 300 ke andar".',
      );
    }
    if (_greetings.any((g) => q == g || q.startsWith('$g '))) {
      return const AssistantReply(
        'Namaste! 😊 Main Swaad Assistant hoon. Mujhse pucho: "spicy veg", "biryani", "200 ke andar", "sabse sasta".',
      );
    }
    if (menu.isEmpty) {
      return const AssistantReply(
        'Abhi menu load nahi hua, thodi der baad try karo.',
      );
    }

    var result = List<Dish>.from(menu);
    final tags = <String>[];

    final nonVeg = RegExp(r'non[\s-]?veg|chicken|mutton|egg|anda|fish');
    if (nonVeg.hasMatch(q)) {
      result = result.where((d) => !d.isVeg).toList();
      tags.add('non-veg');
    } else if (RegExp(r'\bveg\b|vegetarian|shakahari').hasMatch(q)) {
      result = result.where((d) => d.isVeg).toList();
      tags.add('veg');
    }

    final priceMatch = RegExp(r'(\d{2,4})').firstMatch(q);
    if (priceMatch != null) {
      final limit = double.parse(priceMatch.group(1)!);
      result = result.where((d) => d.price <= limit).toList();
      tags.add('₹${limit.toStringAsFixed(0)} ke andar');
    }

    final words = q
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.length >= 3)
        .toList();
    final byText = result.where((d) {
      final hay = '${d.name} ${d.category} ${d.description}'.toLowerCase();
      return words.any((w) => hay.contains(w));
    }).toList();
    final hasTextHit = words.any(
      (w) =>
          menu.any((d) => '${d.name} ${d.category}'.toLowerCase().contains(w)),
    );
    if (hasTextHit && byText.isNotEmpty) {
      result = byText;
    }

    if (RegExp(r'sasta|cheap|kam price|budget').hasMatch(q)) {
      result.sort((a, b) => a.price.compareTo(b.price));
      tags.add('sabse sasta');
    } else if (RegExp(r'best|top|popular|famous|rating').hasMatch(q)) {
      result.sort((a, b) => b.rating.compareTo(a.rating));
      tags.add('top rated');
    } else if (RegExp(r'spicy|teekha|masaledar').hasMatch(q)) {
      final spicy = result
          .where(
            (d) => '${d.name} ${d.description}'.toLowerCase().contains(
              RegExp(r'spic|masala|tikka|chilli|schezwan|tandoori|butter'),
            ),
          )
          .toList();
      if (spicy.isNotEmpty) result = spicy;
      tags.add('spicy');
    } else {
      result.sort((a, b) => b.rating.compareTo(a.rating));
    }

    if (result.isEmpty) {
      return const AssistantReply(
        'Is tarah ki dish nahi mili 😔 Dusra try karo, jaise "pizza" ya "veg 250 ke andar".',
      );
    }

    final top = result.take(5).toList();
    final label = tags.isEmpty ? '' : ' (${tags.join(', ')})';
    return AssistantReply('Ye lo, tumhare liye$label:', top);
  }
}
