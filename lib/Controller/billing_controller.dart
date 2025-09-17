import 'package:cloud_firestore/cloud_firestore.dart';

import '../Model/billing_model.dart';

class BillingService {

  final CollectionReference _billingCollection =
  FirebaseFirestore.instance.collection('billing');
  final _db = FirebaseFirestore.instance;

  // Stream all billing records
  Stream<List<Billing>> streamAllBillings() {
    return _billingCollection
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Billing.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
        .toList(),
    );
  }

  // Filter and sort billings
  List<Billing> filterAndSortBillings({
    required List<Billing> billings,
    required String searchQuery,
    String? paymentMethodFilter,
    DateTime? selectedDate,
  }) {
    List<Billing> filtered = billings;

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((billing) {
        final query = searchQuery.toLowerCase();
        return billing.invoiceID.toLowerCase().contains(query) ||
            billing.paymentMethod.toLowerCase().contains(query);
      }).toList();
    }

    // Apply payment method filter
    if (paymentMethodFilter != null && paymentMethodFilter != 'Payment Method') {
      filtered = filtered.where((billing) {
        return billing.paymentMethod.toLowerCase() ==
            paymentMethodFilter.toLowerCase();
      }).toList();
    }

    // Apply date filter
    if (selectedDate != null) {
      filtered = filtered.where((billing) {
        if (billing.paymentDate == null) return false;
        return billing.paymentDate!.year == selectedDate.year &&
            billing.paymentDate!.month == selectedDate.month &&
            billing.paymentDate!.day == selectedDate.day;
      }).toList();
    }

    return filtered;
  }







}