import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleService {
  final CollectionReference _vehiclesCollection =
  FirebaseFirestore.instance.collection('vehicles');
  final _db = FirebaseFirestore.instance;

  Future<void> addVehicle(Map<String, dynamic> vehicleData) async {
    await _vehiclesCollection.add({
      ...vehicleData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getVehiclesStream() async {
    final db = FirebaseFirestore.instance;

    final vehicleSnap = await db.collection('vehicles').get();
    List<Map<String, dynamic>> result = [];

    for (var v in vehicleSnap.docs) {
      final vehicleData = v.data();
      final customerId = vehicleData['customerId'];

      Map<String, dynamic>? customerData;
      if (customerId != null) {
        final customerSnap =
            await db.collection('customers').doc(customerId).get();
        if (customerSnap.exists) {
          customerData = customerSnap.data();
        }
      }

      result.add({
        'vehicle': vehicleData,
        'customer': customerData,
        'vehicleId': v.id,
      });
    }

    return result;
  }

  Future<void> deleteVehicle(String docId) async {
    await _vehiclesCollection.doc(docId).delete();
  }

  Future<void> updateVehicle(String docId, Map<String, dynamic> updatedData) async {
    await _vehiclesCollection.doc(docId).update(updatedData);
  }

  Future<Map<String, dynamic>> getVehicleDetail(String vehicleId) async {
    final vehicleDoc = await _db.collection('vehicles').doc(vehicleId).get();

    if (!vehicleDoc.exists) {
      throw Exception("Vehicle not found");
    }

    final vehicleData = vehicleDoc.data()!;

    // Fetch related customer
    String? customerId = vehicleData['customerId'];
    Map<String, dynamic>? customerData;

    if (customerId != null) {
      final customerDoc = await _db.collection('customers').doc(customerId).get();
      if (customerDoc.exists) {
        customerData = customerDoc.data();
      }
    }

    return {
      "vehicle": vehicleData,
      "customer": customerData,
    };
  }
  Stream<List<Map<String, dynamic>>> streamVehiclesWithCustomer() {
    return _db.collection('vehicles').orderBy('createdAt', descending: true).snapshots().asyncMap((snap) async {
      final futures = snap.docs.map((d) async {
        final vehicle = Map<String, dynamic>.from(d.data());
        final vehicleId = d.id;

        Map<String, dynamic>? customer;
        final customerId = vehicle['customerId'] as String?;
        if (customerId != null && customerId.isNotEmpty) {
          final custSnap = await _db.collection('customers')
              .doc(customerId)
              .get();
          if (custSnap.exists) {
            customer = Map<String, dynamic>.from(custSnap.data()!);
          }
        }

        return {
          'vehicleId': vehicleId,
          'vehicle': vehicle,
          'customer': customer ?? {},
        };
      }).toList();

      return Future.wait(futures);
    });
  }
}
