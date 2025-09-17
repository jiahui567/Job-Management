import 'package:cloud_firestore/cloud_firestore.dart';

class Billing {
  final String id;
  final String invoiceID;
  final DateTime? paymentDate;
  final String paymentImg;
  final String paymentMethod;
  final String? billingNotes;

Billing ({
    required this.id,
    required this.invoiceID,
    required this.paymentDate,
    required this.paymentImg,
    required this.paymentMethod,
    this.billingNotes,
});

  factory Billing.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Billing(
      id: documentId,
      invoiceID: data['invoiceID'] ?? 'N/A',
      paymentDate: data['paymentDate'] != null
          ? (data['paymentDate'] as Timestamp).toDate()
          : null,
      paymentImg: data['paymentImg'] ?? 'N/A',
      paymentMethod: data['paymentMethod'] ?? 'N/A',
      billingNotes: data['billingNotes'] ?? 'N/A',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'invoiceID': invoiceID,
      'paymentDate': paymentDate != null
          ? Timestamp.fromDate(paymentDate!)
          : null,
      'paymentImg': paymentImg,
      'paymentMethod': paymentMethod,
    };
  }





}




