import 'package:cloud_firestore/cloud_firestore.dart';
import '../Model/cus_history_model.dart';

class HistoryController {
  final _col =
  FirebaseFirestore.instance.collection('communication_history');

  Stream<List<HistoryEntry>> streamForCustomer(String customerId) {
    return _col
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => HistoryEntry.fromDoc(d)).toList());
  }

  /// Last interaction date (createdAt of most recent history)
  Stream<DateTime?> lastInteraction(String customerId) {
    return _col
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((s) {
      if (s.docs.isEmpty) return null;
      final ts = s.docs.first.data()['createdAt'];
      return (ts is Timestamp) ? ts.toDate() : null;
    });
  }

  Future<void> addHistory(HistoryEntry entry) async {
    await _col.add(entry.toMap());
  }

  /// Optional: read Service Type options from a dedicated collection.
  Stream<List<String>> serviceTypeOptions() {
    return FirebaseFirestore.instance
        .collection('service_types')
        .orderBy('name')
        .snapshots()
        .map((s) => s.docs.map((d) => (d['name'] ?? '').toString()).where((e) => e.isNotEmpty).toList());
  }
}
