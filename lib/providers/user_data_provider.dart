import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/address_model.dart';
import '../services/user_data_service.dart';

/// Login hone par addresses, favourites aur role live sunta hai.
class UserDataProvider extends ChangeNotifier {
  final UserDataService _service = UserDataService();

  StreamSubscription<List<AddressModel>>? _addrSub;
  StreamSubscription<Set<String>>? _favSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _roleSub;

  String? _uid;
  List<AddressModel> _addresses = [];
  Set<String> _favourites = {};
  bool _isAdmin = false;

  String? get uid => _uid;
  List<AddressModel> get addresses => _addresses;
  Set<String> get favourites => _favourites;
  bool get isAdmin => _isAdmin;

  AddressModel? get defaultAddress {
    if (_addresses.isEmpty) return null;
    for (final a in _addresses) {
      if (a.isDefault) return a;
    }
    return _addresses.first;
  }

  bool isFavourite(String dishId) => _favourites.contains(dishId);

  /// AuthProvider ke user badalne par call hota hai.
  void setUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _addrSub?.cancel();
    _favSub?.cancel();
    _roleSub?.cancel();
    _addresses = [];
    _favourites = {};
    _isAdmin = false;

    if (uid != null) {
      _addrSub = _service.watchAddresses(uid).listen((list) {
        _addresses = list;
        notifyListeners();
      }, onError: (_) {});
      _favSub = _service.watchFavourites(uid).listen((set) {
        _favourites = set;
        notifyListeners();
      }, onError: (_) {});
      _roleSub = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots()
          .listen((doc) {
            _isAdmin =
                (doc.data()?['role'] ?? 'user')
                    .toString()
                    .trim()
                    .toLowerCase() ==
                'admin';
            notifyListeners();
          }, onError: (_) {});
    }
    notifyListeners();
  }

  Future<void> toggleFavourite(String dishId) async {
    final uid = _uid;
    if (uid == null) return;
    final now = !_favourites.contains(dishId);
    _favourites = {..._favourites};
    if (now) {
      _favourites.add(dishId);
    } else {
      _favourites.remove(dishId);
    }
    notifyListeners();
    await _service.setFavourite(uid, dishId, now);
  }

  Future<void> addAddress(AddressModel a, {required bool makeDefault}) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.addAddress(
      uid,
      a,
      makeDefault: makeDefault || _addresses.isEmpty,
    );
  }

  Future<void> setDefault(String addressId) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.setDefault(uid, addressId);
  }

  Future<void> deleteAddress(String addressId) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.deleteAddress(uid, addressId);
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.updateProfile(uid, name: name, phone: phone);
  }

  Future<Map<String, dynamic>> getProfile() async {
    final uid = _uid;
    if (uid == null) return {};
    return _service.getProfile(uid);
  }

  @override
  void dispose() {
    _addrSub?.cancel();
    _favSub?.cancel();
    _roleSub?.cancel();
    super.dispose();
  }
}
