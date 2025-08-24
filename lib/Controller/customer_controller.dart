import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerController {
  final CollectionReference _customersCollection =
  FirebaseFirestore.instance.collection('customers');

  Future<void> addCustomer(Map<String, dynamic> customerData) async {
    await _customersCollection.add({
      ...customerData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getCustomersStream() {
    return _customersCollection.orderBy('createdAt', descending: true).snapshots();
  }
}
