import 'package:cloud_firestore/cloud_firestore.dart';

class AddressModel {
  final String id;
  final String label;
  final String name;
  final String phone;
  final String fullAddress;
  final String pincode;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.fullAddress,
    required this.pincode,
    this.isDefault = false,
  });

  factory AddressModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final m = doc.data() ?? {};
    return AddressModel(
      id: doc.id,
      label: m['label'] ?? 'Home',
      name: m['name'] ?? '',
      phone: m['phone'] ?? '',
      fullAddress: m['fullAddress'] ?? '',
      pincode: m['pincode'] ?? '',
      isDefault: m['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'label': label,
    'name': name,
    'phone': phone,
    'fullAddress': fullAddress,
    'pincode': pincode,
    'isDefault': isDefault,
  };
}
