import 'package:cloud_firestore/cloud_firestore.dart';
import '../Model/customer_model.dart';

enum CustomerSort { nameAZ, createdAtAsc, createdAtDesc }

class CustomerController {
  final CollectionReference<Map<String, dynamic>> _col = FirebaseFirestore
      .instance
      .collection('customers');

  /// Validate + normalize map (ensures nameLower)
  Map<String, dynamic> _normalize(Map<String, dynamic> data) {
    final name = (data['name'] ?? '').toString().trim();
    final phone = (data['phone'] ?? '').toString().trim();
    final email = (data['email'] ?? '').toString().trim();
    final gender = (data['gender'] ?? '').toString().trim();

    if (name.isEmpty) throw Exception('Name is required');
    if (phone.isEmpty) throw Exception('Phone is required');
    if (email.isEmpty) throw Exception('Email is required');
    if (gender.isEmpty) throw Exception('Gender is required');

    return {
      'name': name,
      'phone': phone,
      'email': email.toLowerCase(),
      'gender': gender,
      'createdAt': FieldValue.serverTimestamp(),
      'nameLower': name.toLowerCase(),
    };
  }

  Future<String> addCustomer(Map<String, dynamic> customerData) async {
    final payload = _normalize(customerData);
    final ref = await _col.add(payload);
    return ref.id;
  }

  Future<String> addCustomerTyped(Customer customer) async {
    final data = customer.toMap();
    data['nameLower'] = customer.name.toLowerCase();
    final ref = await _col.add(data);
    return ref.id;
  }

  Future<void> updateCustomer(String id, Map<String, dynamic> data) async {
    final map = Map<String, dynamic>.from(data);
    if (map.containsKey('name') && map['name'] != null) {
      map['nameLower'] = map['name'].toString().toLowerCase();
    }
    await _col.doc(id).update(map);
  }

  Future<void> deleteCustomer(String id) async => _col.doc(id).delete();

  // ---- Streams / lookups -----------------------------------------------

  Stream<QuerySnapshot<Map<String, dynamic>>> getCustomersStream({
    String search = '',
    CustomerSort sort = CustomerSort.createdAtDesc,
  }) {
    final s = search.trim().toLowerCase();
    Query<Map<String, dynamic>> q = _col;

    if (s.isNotEmpty) {
      q = q.orderBy('nameLower').startAt([s]).endAt(['$s\uf8ff']);
    } else {
      switch (sort) {
        case CustomerSort.nameAZ:
          q = q.orderBy('nameLower');
          break;
        case CustomerSort.createdAtAsc:
          q = q.orderBy('createdAt', descending: false);
          break;
        case CustomerSort.createdAtDesc:
          q = q.orderBy('createdAt', descending: true);
          break;
      }
    }
    return q.snapshots();
  }

  Stream<List<Customer>> customersTyped({
    String search = '',
    CustomerSort sort = CustomerSort.createdAtDesc,
  }) {
    return getCustomersStream(
      search: search,
      sort: sort,
    ).map((snap) => snap.docs.map((d) => Customer.fromDoc(d)).toList());
  }

  Stream<int> countStream({String search = ''}) {
    return getCustomersStream(search: search).map((snap) => snap.docs.length);
  }

  /// Watch one customer by id
  Stream<Customer> watchCustomer(String id) {
    return _col.doc(id).snapshots().map((d) => Customer.fromDoc(d));
  }

  /// Vehicles belonging to a customer (brand/model/plateNumber only)
  Stream<List<Map<String, String>>> streamVehiclesForCustomer(
    String customerId,
  ) {
    return FirebaseFirestore.instance
        .collection('vehicles')
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final m = d.data();
            return {
              'brand': (m['brand'] ?? '').toString(),
              'model': (m['model'] ?? '').toString(),
              'plateNumber': (m['plateNumber'] ?? '').toString(),
            };
          }).toList(),
        );
  }
}
