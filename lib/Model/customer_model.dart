import 'package:cloud_firestore/cloud_firestore.dart';

class Customer {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String gender;
  final Timestamp? createdAt;
  final String nameLower; // for prefix search

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.gender,
    this.createdAt,
    String? nameLower,
  }) : nameLower = (nameLower ?? name.toLowerCase());

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'gender': gender,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'nameLower': nameLower,
    };
  }

  factory Customer.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Customer(
      id: doc.id,
      name: (data['name'] ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      gender: (data['gender'] ?? '').toString(),
      createdAt: data['createdAt'] as Timestamp?,
      nameLower: (data['nameLower'] ?? '').toString(),
    );
  }
}
