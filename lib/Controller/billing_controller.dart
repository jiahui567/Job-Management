import 'package:cloud_firestore/cloud_firestore.dart';

import '../Model/billing_model.dart';
import '../View/invoice/inv_viewBilling.dart';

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

  List<BillingWithStatus> filterAndSortBillingsWithStatus({
    required List<BillingWithStatus> billingsWithStatus,
    String searchQuery = '',
    String? paymentMethodFilter,
    DateTime? selectedDate,
  }) {
    List<BillingWithStatus> filtered = List.from(billingsWithStatus);

    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((bws) {
        final query = searchQuery.toLowerCase();
        final customerName = bws.customerName.toLowerCase();
        final plateNumber = bws.plateNumber.toLowerCase();
        final customerPhone = bws.customerPhone.toLowerCase();

        return customerName.contains(query) ||
            plateNumber.contains(query) ||
            customerPhone.contains(query);
      }).toList();
    }

    // Apply payment method filter
    if (paymentMethodFilter != null && paymentMethodFilter != 'Payment Method') {
      filtered = filtered.where((bws) {
        final billingPaymentMethod = bws.billing.paymentMethod ?? '';
        return billingPaymentMethod.toLowerCase() == paymentMethodFilter.toLowerCase();
      }).toList();
    }

    // Apply date filter
    if (selectedDate != null) {
      filtered = filtered.where((bws) {
        final billing = bws.billing;
        if (billing.paymentDate == null) return false;

        return billing.paymentDate!.year == selectedDate.year &&
            billing.paymentDate!.month == selectedDate.month &&
            billing.paymentDate!.day == selectedDate.day;
      }).toList();
    }

    return filtered;
  }







}