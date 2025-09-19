import 'package:cloud_firestore/cloud_firestore.dart';
import '../Model/invoices_model.dart';
import '../Model/vehicle_model.dart';
import '../Model/vehicleService_model.dart';

class InvoiceService {

  final CollectionReference _invoicesCollection =
  FirebaseFirestore.instance.collection('invoices');
  final _db = FirebaseFirestore.instance;

  final CollectionReference _billingCollection = FirebaseFirestore.instance.collection('billing');

  // New method to get service details with customer and vehicle info
  Future<Map<String, dynamic>> getServiceWithDetails(String serviceId) async {
    try {
      // Get service document
      final serviceDoc = await _db.collection('services').doc(serviceId).get();
      if (!serviceDoc.exists) {
        return {};
      }

      final serviceData = serviceDoc.data() as Map<String, dynamic>;
      final vehicleId = serviceData['vehicleId'] as String?;

      // Get vehicle details
      Map<String, dynamic>? vehicleData;
      Map<String, dynamic>? customerData;

      if (vehicleId != null && vehicleId.isNotEmpty) {
        final vehicleDoc = await _db.collection('vehicles').doc(vehicleId).get();
        if (vehicleDoc.exists) {
          vehicleData = vehicleDoc.data() as Map<String, dynamic>;

          // Get customer details from vehicle
          final customerId = vehicleData['customerId'] as String?;
          if (customerId != null && customerId.isNotEmpty) {
            final customerDoc = await _db.collection('customers').doc(customerId).get();
            if (customerDoc.exists) {
              customerData = customerDoc.data() as Map<String, dynamic>;
              customerData['id'] = customerDoc.id;
            }
          }
        }
      }

      return {
        'service': serviceData,
        'vehicle': vehicleData ?? {},
        'customer': customerData ?? {},
        'serviceId': serviceId,
        'vehicleId': vehicleId ?? '',
      };
    } catch (e) {
      print('Error getting service details: $e');
      return {};
    }
  }



  // Create invoice and billing record
  Future<String?> createInvoiceWithBilling({
    required String serviceId,
    required String customerId,
    required String vehicleId,
    required double totalAmount,
    required Map<String, dynamic> customerData,
    required Map<String, dynamic> vehicleData,
    String? notes,
  }) async {
    try {
      // Create invoice data
      final invoiceData = {
        'serviceID': serviceId,
        'customerID': customerId,
        'vehiclesID': vehicleId, // Keep this field name consistent with your existing code
        'totalAmount': totalAmount,
        'status': 'pending',
        'invoiceNotes': notes ?? '',
        'invoiceDate': FieldValue.serverTimestamp(),
      };

      // Add invoice to Firestore
      final invoiceDocRef = await _invoicesCollection.add(invoiceData);
      final invoiceId = invoiceDocRef.id;

      // Create billing record
      final billingData = {
        'invoiceID': invoiceId,
        'paymentDate': null, // Will be set when payment is made
        'paymentImg': '',
        'paymentMethod': '',
        'billingNotes': '',
        //'status': 'pending', // Add status field for billing
      };

      // Add billing record
      await _billingCollection.add(billingData);

      return invoiceId;
    } catch (e) {
      print('Error creating invoice and billing: $e');
      return null;
    }
  }



// Method to apply filtering and sorting to invoice data
  List<Map<String, dynamic>> filterAndSortInvoices({
    required List<Map<String, dynamic>> invoices,
    String searchQuery = '',
    String? sortValue,
    String statusFilter = 'Status',
    DateTime? selectedDate,
  }) {
    List<Map<String, dynamic>> filteredInvoices = List.from(invoices);

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      filteredInvoices = filteredInvoices.where((invoiceData) {
        final invoice = invoiceData['invoice'];
        final customer = invoiceData['customer'];
        final vehicle = invoiceData['vehicle'];
        final invoiceId = invoiceData['invoiceId'];

        final customerName = (customer['name'] ?? '').toString().toLowerCase();
        final plateNumber = (vehicle['plateNumber'] ?? '').toString().toLowerCase();
        final customerPhone = (customer['phone'] ?? '').toString().toLowerCase();
        final query = searchQuery.toLowerCase();

        return customerName.contains(query) ||
            plateNumber.contains(query) ||
            customerPhone.contains(query) ||
            invoiceId.toLowerCase().contains(query);
      }).toList();
    }

    // Apply status filter
    if (statusFilter != 'Status' && statusFilter.isNotEmpty) {
      filteredInvoices = filteredInvoices.where((invoiceData) {
        final status = invoiceData['invoice']['status'] ?? '';
        return status.toLowerCase() == statusFilter.toLowerCase();
      }).toList();
    }

    // Apply date filter
    if (selectedDate != null) {
      filteredInvoices = filteredInvoices.where((invoiceData) {
        final invoiceDate = invoiceData['invoice']['invoiceDate'] as Timestamp?;
        if (invoiceDate == null) return false;

        final invoiceDateObj = invoiceDate.toDate();
        return invoiceDateObj.year == selectedDate.year &&
            invoiceDateObj.month == selectedDate.month &&
            invoiceDateObj.day == selectedDate.day;
      }).toList();
    }

    // Apply sorting
    if (sortValue != null && sortValue != 'Sort By') {
      filteredInvoices.sort((a, b) {
        switch (sortValue) {
          case 'Customer Name A-Z':
            final nameA = (a['customer']['name'] ?? '').toString().toLowerCase();
            final nameB = (b['customer']['name'] ?? '').toString().toLowerCase();
            return nameA.compareTo(nameB);

          case 'Customer Name Z-A':
            final nameA = (a['customer']['name'] ?? '').toString().toLowerCase();
            final nameB = (b['customer']['name'] ?? '').toString().toLowerCase();
            return nameB.compareTo(nameA);

          case 'Amount High to Low':
            final amountA = (a['invoice']['totalAmount'] ?? 0.0) as num;
            final amountB = (b['invoice']['totalAmount'] ?? 0.0) as num;
            return amountB.compareTo(amountA);

          case 'Amount Low to High':
            final amountA = (a['invoice']['totalAmount'] ?? 0.0) as num;
            final amountB = (b['invoice']['totalAmount'] ?? 0.0) as num;
            return amountA.compareTo(amountB);

          default:
            return 0;
        }
      });
    }

    return filteredInvoices;
  }






  // Stream for ALL invoices with customer + vehicle details
  Stream<List<Map<String, dynamic>>> streamAllInvoicesWithDetails() {
    return _invoicesCollection
        .orderBy('invoiceDate', descending: true)
        .snapshots()
        .asyncMap((snap) async {
      final futures = snap.docs.map((doc) async {
        final invoiceData = Map<String, dynamic>.from(doc.data() as Map);
        final invoiceId = doc.id;

        // Fetch customer
        Map<String, dynamic>? customer;
        final customerId = invoiceData['customerID'] as String?;
        if (customerId != null && customerId.isNotEmpty) {
          final custSnap = await _db.collection('customers').doc(customerId).get();
          if (custSnap.exists) {
            customer = Map<String, dynamic>.from(custSnap.data()!);
          }
        }

        // Fetch vehicle via service
        Map<String, dynamic>? vehicle;
        final serviceId = invoiceData['serviceID'] as String?;
        if (serviceId != null && serviceId.isNotEmpty) {
          // First get the service to get vehicleId
          final serviceSnap = await _db.collection('services').doc(serviceId).get();
          if (serviceSnap.exists) {
            final serviceData = serviceSnap.data() as Map<String, dynamic>;
            final vehicleId = serviceData['vehicleId'] as String?;

            if (vehicleId != null && vehicleId.isNotEmpty) {
              final vehSnap = await _db.collection('vehicles').doc(vehicleId).get();
              if (vehSnap.exists) {
                vehicle = Map<String, dynamic>.from(vehSnap.data()!);
              }
            }
          }
        }

        return {
          'invoiceId': invoiceId,
          'invoice': invoiceData,
          'customer': customer ?? {},
          'vehicle': vehicle ?? {},
        };
      }).toList();

      return Future.wait(futures);
    });
  }


  // Stream for recent invoices with customer + vehicle details
  Stream<List<Map<String, dynamic>>> streamRecentInvoicesWithDetails() {
    return _invoicesCollection
        .orderBy('invoiceDate', descending: true)
        .limit(10)
        .snapshots()
        .asyncMap((snap) async {
      final futures = snap.docs.map((doc) async {
        final invoiceData = Map<String, dynamic>.from(doc.data() as Map);
        final invoiceId = doc.id;

        // Fetch customer
        Map<String, dynamic>? customer;
        final customerId = invoiceData['customerID'] as String?;
        if (customerId != null && customerId.isNotEmpty) {
          final custSnap = await _db.collection('customers').doc(customerId).get();
          if (custSnap.exists) {
            customer = Map<String, dynamic>.from(custSnap.data()!);
          }
        }

        // Fetch vehicle via service
        Map<String, dynamic>? vehicle;
        final serviceId = invoiceData['serviceID'] as String?;
        if (serviceId != null && serviceId.isNotEmpty) {
          // First get the service to get vehicleId
          final serviceSnap = await _db.collection('services').doc(serviceId).get();
          if (serviceSnap.exists) {
            final serviceData = serviceSnap.data() as Map<String, dynamic>;
            final vehicleId = serviceData['vehicleId'] as String?;

            if (vehicleId != null && vehicleId.isNotEmpty) {
              final vehSnap = await _db.collection('vehicles').doc(vehicleId).get();
              if (vehSnap.exists) {
                vehicle = Map<String, dynamic>.from(vehSnap.data()!);
              }
            }
          }
        }

        return {
          'invoiceId': invoiceId,
          'invoice': invoiceData,
          'customer': customer ?? {},
          'vehicle': vehicle ?? {},
        };
      }).toList();

      return Future.wait(futures);
    });
  }

  // Alternative streamInvoiceDetails method that doesn't require composite index
  Stream<Map<String, dynamic>> streamInvoiceDetails(String invoiceId) {
    return _invoicesCollection
        .doc(invoiceId)
        .snapshots()
        .asyncMap((invoiceSnap) async {
      if (!invoiceSnap.exists) {
        return {};
      }

      final invoiceData = Map<String, dynamic>.from(invoiceSnap.data() as Map);

      // Fetch customer
      Map<String, dynamic>? customer;
      final customerId = invoiceData['customerID'] as String?;
      if (customerId != null && customerId.isNotEmpty) {
        final custSnap = await _db.collection('customers').doc(customerId).get();
        if (custSnap.exists) {
          customer = Map<String, dynamic>.from(custSnap.data()!);
        }
      }

      // Fetch vehicle via service
      Map<String, dynamic>? vehicle;
      final serviceId = invoiceData['serviceID'] as String?;
      String? vehicleId;

      if (serviceId != null && serviceId.isNotEmpty) {
        // First get the service to get vehicleId
        final serviceSnap = await _db.collection('services').doc(serviceId).get();
        if (serviceSnap.exists) {
          final serviceData = serviceSnap.data() as Map<String, dynamic>;
          vehicleId = serviceData['vehicleId'] as String?;

          if (vehicleId != null && vehicleId.isNotEmpty) {
            final vehSnap = await _db.collection('vehicles').doc(vehicleId).get();
            if (vehSnap.exists) {
              vehicle = Map<String, dynamic>.from(vehSnap.data()!);
            }
          }
        }
      }

      // Alternative approach: Query by vehicleId only, then filter by date in code
      List<Map<String, dynamic>> services = [];
      final invoiceDate = invoiceData['invoiceDate'] as Timestamp?;

      if (invoiceDate != null && serviceId != null && serviceId.isNotEmpty) {
        // Get the service directly since we have serviceID
        final serviceSnap = await _db.collection('services').doc(serviceId).get();
        if (serviceSnap.exists) {
          final serviceData = Map<String, dynamic>.from(serviceSnap.data()!);
          serviceData['id'] = serviceSnap.id;
          services.add(serviceData);
        }
      }

      return {
        'invoiceId': invoiceId,
        'invoice': invoiceData,
        'customer': customer ?? {},
        'vehicle': vehicle ?? {},
        'services': services,
      };
    });
  }

  // Alternative method: Query by date range only (if you have fewer services than vehicles)
  Stream<Map<String, dynamic>> streamInvoiceDetailsAlternative2(String invoiceId) {
    return _invoicesCollection
        .doc(invoiceId)
        .snapshots()
        .asyncMap((invoiceSnap) async {
      if (!invoiceSnap.exists) {
        return {};
      }

      final invoiceData = Map<String, dynamic>.from(invoiceSnap.data() as Map);

      // Fetch customer
      Map<String, dynamic>? customer;
      final customerId = invoiceData['customerID'] as String?;
      if (customerId != null && customerId.isNotEmpty) {
        final custSnap = await _db.collection('customers').doc(customerId).get();
        if (custSnap.exists) {
          customer = Map<String, dynamic>.from(custSnap.data()!);
        }
      }

      // Fetch vehicle via service
      Map<String, dynamic>? vehicle;
      final serviceId = invoiceData['serviceID'] as String?;
      String? vehicleId;

      if (serviceId != null && serviceId.isNotEmpty) {
        // First get the service to get vehicleId
        final serviceSnap = await _db.collection('services').doc(serviceId).get();
        if (serviceSnap.exists) {
          final serviceData = serviceSnap.data() as Map<String, dynamic>;
          vehicleId = serviceData['vehicleId'] as String?;

          if (vehicleId != null && vehicleId.isNotEmpty) {
            final vehSnap = await _db.collection('vehicles').doc(vehicleId).get();
            if (vehSnap.exists) {
              vehicle = Map<String, dynamic>.from(vehSnap.data()!);
            }
          }
        }
      }

      // Query by service ID directly since we have it
      List<Map<String, dynamic>> services = [];
      final invoiceDate = invoiceData['invoiceDate'] as Timestamp?;

      if (invoiceDate != null && serviceId != null && serviceId.isNotEmpty) {
        // Get the service directly
        final serviceSnap = await _db.collection('services').doc(serviceId).get();
        if (serviceSnap.exists) {
          final serviceData = Map<String, dynamic>.from(serviceSnap.data()!);
          serviceData['id'] = serviceSnap.id;
          services.add(serviceData);
        }
      }

      return {
        'invoiceId': invoiceId,
        'invoice': invoiceData,
        'customer': customer ?? {},
        'vehicle': vehicle ?? {},
        'services': services,
      };
    });
  }


  // Get invoices by status
  Future<List<Invoice>> getInvoicesByStatus(String status) async {
    try {
      QuerySnapshot querySnapshot = await _invoicesCollection
          .where('status', isEqualTo: status)
          .orderBy('invoiceDate', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return Invoice.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e) {
      print('Error fetching invoices by status: $e');
      return [];
    }
  }

  // Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      // Get all invoices
      QuerySnapshot allInvoices = await _invoicesCollection.get();

      // Get paid invoices
      QuerySnapshot paidInvoices = await _invoicesCollection
          .where('status', isEqualTo: 'paid')
          .get();

      // Get pending invoices
      QuerySnapshot pendingInvoices = await _invoicesCollection
          .where('status', isEqualTo: 'pending')
          .get();

      // Calculate totals
      double totalPaidAmount = 0.0;
      double totalPendingAmount = 0.0;
      double totalEarnings = 0.0;

      for (var doc in paidInvoices.docs) {
        final data = doc.data() as Map<String, dynamic>;
        totalPaidAmount += (data['totalAmount'] ?? 0.0).toDouble();
      }

      for (var doc in pendingInvoices.docs) {
        final data = doc.data() as Map<String, dynamic>;
        totalPendingAmount += (data['totalAmount'] ?? 0.0).toDouble();
      }

      totalEarnings = totalPaidAmount; // Earnings = paid amounts

      return {
        'totalInvoices': allInvoices.docs.length,
        'totalPaid': totalPaidAmount.toDouble(),
        'totalPending': totalPendingAmount.toDouble(),
        'totalEarnings': totalEarnings.toDouble(),
        'paidCount': paidInvoices.docs.length,
        'pendingCount': pendingInvoices.docs.length,
      };
    } catch (e) {
      print('Error fetching dashboard stats: $e');
      return {
        'totalInvoices': 0,
        'totalPaid': 0.0,
        'totalPending': 0.0,
        'totalEarnings': 0.0,
        'paidCount': 0,
        'pendingCount': 0,
      };
    }
  }

  Future<List<Map<String, dynamic>>> getServicesWithoutInvoice() async {
    final invoiceDocs = await _invoicesCollection.get();
    final invoicedServiceIds = invoiceDocs.docs
        .map((doc) => (doc.data() as Map<String, dynamic>)['serviceID'] as String?)
        .where((id) => id != null && id.isNotEmpty)
        .cast<String>()
        .toSet();

    final serviceSnap = await _db.collection('services').get();

    final servicesWithoutInvoice = <Map<String, dynamic>>[];

    for (final doc in serviceSnap.docs) {
      if (!invoicedServiceIds.contains(doc.id)) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;

        // Debug: Print all keys in the service document
        print('Service ${doc.id} keys: ${data.keys.toList()}');

        // Get vehicle information to include plate number
        final vehicleId = data['vehicleId'];
        print('Vehicle ID found: $vehicleId');

        String plateNumber = 'N/A';

        if (vehicleId != null && vehicleId.isNotEmpty) {
          try {
            final vehicleDoc = await _db.collection('vehicles').doc(vehicleId).get();
            if (vehicleDoc.exists) {
              final vehicleData = vehicleDoc.data() as Map<String, dynamic>?;
              print('Vehicle data: $vehicleData');
              plateNumber = vehicleData?['plateNumber'] ?? 'N/A';
              print('Plate number: $plateNumber');
            } else {
              print('Vehicle document $vehicleId does not exist');
            }
          } catch (e) {
            print('Error fetching vehicle $vehicleId: $e');
          }
        } else {
          print('No vehicleId found or vehicleId is empty');
        }

        data['plateNumber'] = plateNumber;
        servicesWithoutInvoice.add(data);
      }
    }

    return servicesWithoutInvoice;
  }









}