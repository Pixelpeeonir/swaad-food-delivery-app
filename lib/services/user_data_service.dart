import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/address_model.dart';

/// Addresses aur favourites ka Firestore kaam.
class UserDataService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _addresses(String uid) =>
      _db.collection('users').doc(uid).collection('addresses');

  CollectionReference<Map<String, dynamic>> _favourites(String uid) =>
      _db.collection('users').doc(uid).collection('favourites');

  // ---------- Addresses ----------
  Stream<List<AddressModel>> watchAddresses(String uid) {
    return _addresses(
      uid,
    ).snapshots().map((s) => s.docs.map(AddressModel.fromFirestore).toList());
  }

  Future<void> addAddress(
    String uid,
    AddressModel a, {
    required bool makeDefault,
  }) async {
    final ref = _addresses(uid).doc();
    final batch = _db.batch();
    if (makeDefault) {
      final old = await _addresses(
        uid,
      ).where('isDefault', isEqualTo: true).get();
      for (final d in old.docs) {
        batch.update(d.reference, {'isDefault': false});
      }
    }
    final data = a.toMap();
    data['isDefault'] = makeDefault;
    batch.set(ref, data);
    await batch.commit();
  }

  Future<void> setDefault(String uid, String addressId) async {
    final all = await _addresses(uid).get();
    final batch = _db.batch();
    for (final d in all.docs) {
      batch.update(d.reference, {'isDefault': d.id == addressId});
    }
    await batch.commit();
  }

  Future<void> deleteAddress(String uid, String addressId) {
    return _addresses(uid).doc(addressId).delete();
  }

  // ---------- Favourites ----------
  Stream<Set<String>> watchFavourites(String uid) {
    return _favourites(
      uid,
    ).snapshots().map((s) => s.docs.map((d) => d.id).toSet());
  }

  Future<void> setFavourite(String uid, String dishId, bool fav) {
    final ref = _favourites(uid).doc(dishId);
    if (fav) {
      return ref.set({
        'dishId': dishId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return ref.delete();
  }

  // ---------- Profile ----------
  Future<void> updateProfile(
    String uid, {
    required String name,
    required String phone,
  }) {
    return _db.collection('users').doc(uid).set({
      'name': name,
      'phone': phone,
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>> getProfile(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    return snap.data() ?? {};
  }
}
