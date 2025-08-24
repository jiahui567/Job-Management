import 'package:cloud_firestore/cloud_firestore.dart';

Future<List<Map<String, dynamic>>> fetchSpareParts() async {
  final snapshot = await FirebaseFirestore.instance.collection('spare_parts').get();
  return snapshot.docs.map((doc) => {
    'id': doc.id,
    ...doc.data(),
  }).toList();
}