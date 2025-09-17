import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryEntry {
  final String id;
  final String customerId;
  final String staffName;
  final String serviceType;
  final String communicationMethod;
  final String description;
  final Timestamp? createdAt;

  HistoryEntry({
    required this.id,
    required this.customerId,
    required this.staffName,
    required this.serviceType,
    required this.communicationMethod,
    required this.description,
    this.createdAt,
  });

  factory HistoryEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    final method = (m['communicationMethod'] ?? m['channel'] ?? '').toString();
    final desc = (m['description'] ?? m['notes'] ?? '').toString();

    return HistoryEntry(
      id: doc.id,
      customerId: (m['customerId'] ?? '').toString(),
      staffName: (m['staffName'] ?? '').toString(),
      serviceType: (m['serviceType'] ?? '').toString(),
      communicationMethod: method,
      description: desc,
      createdAt: m['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() => {
    'customerId': customerId,
    'staffName': staffName,
    'serviceType': serviceType,
    'communicationMethod': communicationMethod,
    'description': description,
    'createdAt': createdAt ?? FieldValue.serverTimestamp(),
  };

  HistoryEntry copyWith({
    String? id,
    String? customerId,
    String? staffName,
    String? serviceType,
    String? communicationMethod,
    String? description,
    Timestamp? createdAt,
  }) {
    return HistoryEntry(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      staffName: staffName ?? this.staffName,
      serviceType: serviceType ?? this.serviceType,
      communicationMethod: communicationMethod ?? this.communicationMethod,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
