import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleService {
  final CollectionReference _vehiclesCollection =
  FirebaseFirestore.instance.collection('vehicles');

  Future<void> addVehicle(Map<String, dynamic> vehicleData) async {
    await _vehiclesCollection.add({
      ...vehicleData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getVehiclesStream() {
    return _vehiclesCollection.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> deleteVehicle(String docId) async {
    await _vehiclesCollection.doc(docId).delete();
  }

  Future<void> updateVehicle(String docId, Map<String, dynamic> updatedData) async {
    await _vehiclesCollection.doc(docId).update(updatedData);
  }

}
