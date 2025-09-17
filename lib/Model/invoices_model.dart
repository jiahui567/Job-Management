import 'package:cloud_firestore/cloud_firestore.dart';

class Invoice {
  final String id;
  final String serviceID;
  final String billingID;
  final String customerID;
  final DateTime? invoiceDate;
  final String status;
  final double totalAmount;
  final String? invoiceNotes;

  // used when creating a new Invoice object in your app
  Invoice({
    required this.id,
    required this.serviceID,
    required this.billingID,
    required this.customerID,
    required this.invoiceDate,
    required this.status,
    required this.totalAmount,
    this.invoiceNotes,
  });

  // Vehicle = blueprint for storing vehicle info.
  // fromFirestore() = convert Firestore data → Dart object.
  // toMap() = convert Dart object → Firestore document.

  factory Invoice.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Invoice(
      id: documentId,
        billingID: data['billingID'] ?? 'N/A',
        customerID: data['customerID'] ?? 'N/A',
      serviceID: data['serviceID'] ?? 'N/A',
      invoiceDate: data['invoiceDate'] != null
          ? (data['invoiceDate'] as Timestamp).toDate()
          : null,
        status: data['status'] ?? 'N/A',
        totalAmount: (data['totalAmount'] is int)
            ? (data['totalAmount'] as int).toDouble()
            : (data['totalAmount'] ?? 0.0).toDouble(),
        invoiceNotes: data['invoiceNotes'] ?? 'N/A',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'billingID': billingID,
      'customerID': customerID,
      'serviceID': serviceID,
      'invoiceDate': invoiceDate != null ? Timestamp.fromDate(invoiceDate!) : null,
      'status': status,
      'totalAmount': totalAmount,
      'invoiceNotes': invoiceNotes,
    };
  }


}




