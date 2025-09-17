import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import '../Model/spare_part_model.dart';

class SparePartController {
  final CollectionReference sparePartsCollection =
  FirebaseFirestore.instance.collection('spare_parts');

  Future<void> addSparePart(SparePart sparePart) async {
    try {
      await sparePartsCollection.add(sparePart.toJson());
    } catch (e) {
      print("Error adding spare part: $e");
    }
  }

  Future<void> updateSparePart(String docId, SparePart sparePart) async {
    try {
      await sparePartsCollection.doc(docId).update(sparePart.toJson());
    } catch (e) {
      print("Error updating spare part: $e");
    }
  }

  Future<void> deleteSparePart(String docId) async {
    try {
      await sparePartsCollection.doc(docId).delete();
    } catch (e) {
      print("Error deleting spare part: $e");
    }
  }

  Stream<List<SparePart>> getSpareParts() {
    return sparePartsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return SparePart(
          partName: data['partName'] ?? '',
          partId: data['partId'],
          category: data['category'] ?? '',
          unitType: data['unitType'] ?? '',
          description: data['description'] ?? '',
          quantity: data['quantity'] ?? 0,
          expectedDateNeeded: DateTime.parse(data['expectedDateNeeded']),
          requesterName: data['requesterName'] ?? '',
          department: data['department'] ?? '',
          urgency: data['urgency'] ?? 'Low',
          requestId: data['requestId'],
          imagePath: data['imagePath'],
          requestedDate: data['requestedDate'],
          price: data['price'],
        );
      }).toList();
    });
  }

  Future<List<Map<String, dynamic>>> fetchSpareParts() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('spare_parts') // make sure this EXACT name exists
          .limit(100)
          .get();

      debugPrint('[fetchSpareParts] docs: ${snap.size}');
      for (final d in snap.docs) {
        debugPrint('→ ${d.id}  ${d.data()}');
      }

      return snap.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        return {
          'id': d.id,
          'partName': data['partName'] ?? '',
          'partId': data['partId'] ?? '',
          'quantity': (data['quantity'] ?? 0),
          'price': (data['price'] ?? 0).toDouble(),
          'category':data['category'] ?? '',
          'department':data['department']??'',
          // 'imageUrl': data['imageUrl'],
        };
      }).toList();
    } catch (e, st) {
      debugPrint('[fetchSpareParts] ERROR: $e\n$st');
      rethrow; // so the UI can show error
    }
  }

  Future<Map<String, dynamic>?> fetchSparePartDetail(sparePartId) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('spare_parts')
          .doc(sparePartId)
          .get();

      if (!snap.exists) return null;
      return snap.data();
    } catch (e, st) {
      debugPrint('[fetchSparePart] ERROR: $e\n$st');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchLowStockParts() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('spare_parts')
          .where('quantity', isGreaterThanOrEqualTo: 1)
          .where('quantity', isLessThan: 10)
          .get();

      debugPrint('[fetchLowStockParts] docs: ${snap.size}');
      for (final d in snap.docs) {
        debugPrint('→ ${d.id} ${d.data()}');
      }

      return snap.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        return {
          'id': d.id,
          'partName': data['partName'] ?? '',
          'partId': data['partId'] ?? '',
          'quantity': (data['quantity'] ?? 0),
          'price': (data['price'] ?? 0).toDouble(),
          'category': data['category'] ?? '',
          'department': data['department'] ?? '',
          'imageUrl': data['imageUrl'] ?? '',
        };
      }).toList();
    } catch (e, st) {
      debugPrint('[fetchLowStockParts] ERROR: $e\n$st');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchOutOfStockParts() async {
    final snap = await FirebaseFirestore.instance
        .collection('spare_parts')
        .where('quantity', isEqualTo: 0)
        .get();

    return snap.docs.map((d) => {
      'id': d.id,
      ...d.data(),
    }).toList();
  }

  Future<void> restockSparePart({
    required String docId,
    required int quantityToAdd,
    String? supplier,
    String? warehouse,
    String? notes,
  }) async {
    //TODO  need add into the stock, currently only direct update the value to what quantity
    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final docRef = FirebaseFirestore.instance.collection('spare_parts').doc(docId);
        final snapshot = await tx.get(docRef);

        if (!snapshot.exists) {
          throw Exception("Spare part not found");
        }

        final currentQty = (snapshot['quantity'] ?? 0) as int;

        tx.update(docRef, {
          'quantity': currentQty + quantityToAdd,
          'lastRestocked': DateTime.now().toIso8601String(),
          if (supplier != null) 'lastSupplier': supplier,
          if (warehouse != null) 'lastWarehouse': warehouse,
          if (notes != null && notes.isNotEmpty) 'lastNotes': notes,
        });
      });

      debugPrint("✅ Restock success for $docId (+$quantityToAdd)");
    } catch (e, st) {
      debugPrint("❌ Restock failed: $e\n$st");
      rethrow; // let UI show snackbar
    }
  }

}
