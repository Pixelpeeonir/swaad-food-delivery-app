import 'dart:async';
import 'package:flutter/material.dart';

import '../models/dish.dart';
import '../models/food_category.dart';
import '../services/dish_service.dart';
import '../services/seed_service.dart';

class DishProvider extends ChangeNotifier {
  final DishService _service = DishService();

  List<Dish> _dishes = [];
  List<FoodCategory> _categories = [];
  bool _loadingDishes = true;
  bool _loadingCategories = true;
  String? _error;

  StreamSubscription? _dishSub;
  StreamSubscription? _catSub;

  DishProvider() {
    _listen();
  }

  List<Dish> get dishes => _dishes;
  List<FoodCategory> get categories => _categories;
  bool get isLoading => _loadingDishes || _loadingCategories;
  String? get error => _error;

  void _listen() {
    _loadingDishes = true;
    _loadingCategories = true;
    _error = null;
    _dishSub?.cancel();
    _catSub?.cancel();

    _dishSub = _service.watchDishes().listen(
      (list) {
        _dishes = list;
        _loadingDishes = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _loadingDishes = false;
        notifyListeners();
      },
    );

    _catSub = _service.watchCategories().listen(
      (list) {
        _categories = list;
        _loadingCategories = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _loadingCategories = false;
        notifyListeners();
      },
    );
  }

  void retry() {
    _listen();
    notifyListeners();
  }

  Future<void> seed() => SeedService.seedAll();

  @override
  void dispose() {
    _dishSub?.cancel();
    _catSub?.cancel();
    super.dispose();
  }
}
