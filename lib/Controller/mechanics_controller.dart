import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_flow/Model/mechanics_model.dart';

class MechanicsController {
  final CollectionReference _mechanicsCollection =
  FirebaseFirestore.instance.collection('mechanics');
  final _db = FirebaseFirestore.instance;

  Stream<List<Mechanics>> getMechanicsStream() {
    return _mechanicsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Mechanics.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // Get all mechanics (one-time fetch)
  Future<List<Mechanics>> getAllMechanics() async {
    try {
      final querySnapshot = await _mechanicsCollection.get();

      return querySnapshot.docs.map((doc) {
        return Mechanics.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e) {
      print('Error fetching mechanics: $e');
      return [];
    }
  }

  // Get mechanic by ID (one-time fetch)
  Future<Mechanics?> getMechanicById(String mechanicId) async {
    try {
      final doc = await _mechanicsCollection.doc(mechanicId).get();

      if (doc.exists) {
        return Mechanics.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } catch (e) {
      print('Error fetching mechanic: $e');
      return null;
    }
  }

  // Get mechanics count
  Future<int> getMechanicsCount() async {
    try {
      final querySnapshot = await _mechanicsCollection.get();
      return querySnapshot.docs.length;
    } catch (e) {
      print('Error getting mechanics count: $e');
      return 0;
    }
  }
}
