import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryEntry {
  final String id;
  final String customerId;
  final String staffName;
  final String serviceType;
  final String channel; // call | sms | whatsapp | email | face
  final String notes;
  final Timestamp? createdAt;

  HistoryEntry({
    required this.id,
    required this.customerId,
    required this.staffName,
    required this.serviceType,
    required this.channel,
    required this.notes,
    this.createdAt,
  });

  factory HistoryEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return HistoryEntry(
      id: doc.id,
      customerId: (m['customerId'] ?? '').toString(),
      staffName: (m['staffName'] ?? '').toString(),
      serviceType: (m['serviceType'] ?? '').toString(),
      channel: (m['channel'] ?? '').toString(),
      notes: (m['notes'] ?? '').toString(),
      createdAt: m['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() => {
    'customerId': customerId,
    'staffName': staffName,
    'serviceType': serviceType,
    'channel': channel,
    'notes': notes,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
