import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../Controller/billing_controller.dart';
import '../../Model/billing_model.dart';

class BillingWithStatus {
  final Billing billing;
  final String status;
  final String customerPhone;
  final String customerName;
  final String plateNumber;
  final double totalAmount;

  BillingWithStatus({
    required this.billing,
    required this.status,
    required this.customerPhone,
    required this.customerName,
    required this.plateNumber,
    required this.totalAmount,
  });
}

class INVViewBillingWidget extends StatefulWidget {
  const INVViewBillingWidget({super.key});

  static String routeName = 'INV_ViewBilling';
  static String routePath = 'iNVViewBilling';

  @override
  State<INVViewBillingWidget> createState() => _INVViewBillingWidgetState();
}

class _INVViewBillingWidgetState extends State<INVViewBillingWidget> {
  List<Billing> _allBillings = [];
  List<BillingWithStatus> _filteredBillingWithStatusList = [];
  final BillingService _billingService = BillingService();
  List<BillingWithStatus> _billingWithStatusList = [];

  final TextEditingController _searchController = TextEditingController();
  String? _paymentMethodFilter = 'Payment Method';
  DateTime? _selectedDate;

  // Options for dropdowns
  final List<String> _paymentMethodOptions = [
    'Payment Method',
    'Credit Card',
    'Online Transfer',
    'Cash',
    'Debit Card'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadBillingsWithStatus();
    _searchController.addListener(() {
      _applyFilters();
    });
  }

  void _applyFilters() {
    final filtered = _billingWithStatusList.where((bws) {
      final billing = bws.billing;

      // Search filter - now includes customer name and plate
      final searchQuery = _searchController.text.trim().toLowerCase();
      final matchesSearch = searchQuery.isEmpty ||
          billing.invoiceID.toLowerCase().contains(searchQuery) ||
          bws.customerName.toLowerCase().contains(searchQuery) ||
          bws.plateNumber.toLowerCase().contains(searchQuery);

      // Payment method filter - handle null paymentMethod
      final paymentMethodFilter = _paymentMethodFilter;
      final billingPaymentMethod = billing.paymentMethod ?? '';
      final matchesPaymentMethod = paymentMethodFilter == null ||
          paymentMethodFilter == 'Payment Method' ||
          billingPaymentMethod.toLowerCase() == paymentMethodFilter.toLowerCase();

      // Date filter
      final selectedDate = _selectedDate;
      final matchesDate = selectedDate == null ||
          (billing.paymentDate != null &&
              billing.paymentDate!.year == selectedDate.year &&
              billing.paymentDate!.month == selectedDate.month &&
              billing.paymentDate!.day == selectedDate.day);

      return matchesSearch && matchesPaymentMethod && matchesDate;
    }).toList();

    setState(() {
      _filteredBillingWithStatusList = filtered;
    });
  }

  void _loadBillingsWithStatus() {
    _billingService.streamAllBillings().listen((billings) async {
      List<BillingWithStatus> combinedList = [];

      for (var billing in billings) {
        try {
          // Fetch invoice document by billing.invoiceID
          final invoiceDoc = await FirebaseFirestore.instance
              .collection('invoices')
              .doc(billing.invoiceID)
              .get();

          String invoiceStatus = 'unknown';
          double totalAmount = 0.0;
          String customerID = '';
          String serviceID = '';

          if (invoiceDoc.exists) {
            final data = invoiceDoc.data() as Map<String, dynamic>?;
            invoiceStatus = data?['status'] ?? 'unknown';
            totalAmount = (data?['totalAmount'] ?? 0.0).toDouble();
            customerID = data?['customerID']?.toString() ?? '';
            serviceID = data?['serviceID']?.toString() ?? '';
          }

          // Fetch customer name
          String customerName = 'Unknown Customer';
          String customerPhone = 'Unknown Phone Number';
          if (customerID.isNotEmpty) {
            final customerDoc = await FirebaseFirestore.instance
                .collection('customers')
                .doc(customerID)
                .get();

            if (customerDoc.exists) {
              final customerData = customerDoc.data() as Map<String, dynamic>?;
              customerName = customerData?['name']?.toString() ?? 'Unknown Customer';
            }

            if (customerDoc.exists) {
              final customerData = customerDoc.data() as Map<String, dynamic>?;
              customerPhone = customerData?['phone']?.toString() ?? 'Unknown Phone Number';
            }
          }

          // Fetch vehicle plate number through serviceID -> vehicleId
          String plateNumber = '-';
          if (serviceID.isNotEmpty) {
            final serviceDoc = await FirebaseFirestore.instance
                .collection('services')
                .doc(serviceID)
                .get();

            if (serviceDoc.exists) {
              final serviceData = serviceDoc.data() as Map<String, dynamic>?;
              final vehicleId = serviceData?['vehicleId']?.toString() ?? '';

              if (vehicleId.isNotEmpty) {
                final vehicleDoc = await FirebaseFirestore.instance
                    .collection('vehicles')
                    .doc(vehicleId)
                    .get();

                if (vehicleDoc.exists) {
                  final vehicleData = vehicleDoc.data() as Map<String, dynamic>?;
                  plateNumber = vehicleData?['plateNumber']?.toString() ?? '-';
                }
              }
            }
          }

          combinedList.add(BillingWithStatus(
            billing: billing,
            status: invoiceStatus,
            customerName: customerName,
            customerPhone: customerPhone,
            plateNumber: plateNumber,
            totalAmount: totalAmount,
          ));
        } catch (e) {
          print('Error loading billing data for ${billing.id}: $e');
          // Add with default values if there's an error
          combinedList.add(BillingWithStatus(
            billing: billing,
            status: 'error',
            customerPhone: 'Error loading',
            customerName: 'Error loading',
            plateNumber: '-',
            totalAmount: 0.0,
          ));
        }
      }

      setState(() {
        _billingWithStatusList = combinedList;
        _applyFilters();
      });
    });
  }

  // Function to show billing details or update form based on status
  void _showBillingDetails(BillingWithStatus billingWithStatus) {
    if (billingWithStatus.status.toLowerCase() == 'pending') {
      _showUpdateBillingDialog(billingWithStatus);
    } else {
      _showBillingInfoDialog(billingWithStatus);
    }
  }

  // Function to show update billing dialog for pending payments
  void _showUpdateBillingDialog(BillingWithStatus billingWithStatus) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return UpdateBillingDialog(billingWithStatus: billingWithStatus);
      },
    );
  }

  // Function to show billing info dialog for paid payments
  void _showBillingInfoDialog(BillingWithStatus billingWithStatus) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BillingInfoDialog(billingWithStatus: billingWithStatus);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFECEC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF021036),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
            size: 24,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Billing & Payments',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: SafeArea(
        top: true,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              // Search and filter section
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 0),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Search field
                        Container(
                          decoration: BoxDecoration(
                            boxShadow: const [
                              BoxShadow(
                                blurRadius: 4,
                                color: Color(0x33000000),
                                offset: Offset(0, 2),
                              ),
                            ],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: TextFormField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search by Invoice ID, Customer, or Plate',
                              hintStyle: const TextStyle(
                                color: Color(0xFF08415A),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0xFFE0E3E7),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Color(0x00000000),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: const Icon(Icons.search),
                            ),
                            style: const TextStyle(color: Color(0xFF0A4B5E)),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Filter row
                        Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            // Date filter button
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 4,
                                      color: Color(0x33000000),
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    final DateTime? pickedDate = await showDatePicker(
                                      context: context,
                                      initialDate: _selectedDate ?? DateTime.now(),
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime(2100),
                                      builder: (BuildContext context, Widget? child) {
                                        return Theme(
                                          data: ThemeData.light().copyWith(
                                            colorScheme: const ColorScheme.light(
                                              primary: Color(0xFF0A4B5E),
                                              onPrimary: Colors.white,
                                            ),
                                            dialogBackgroundColor: Colors.white,
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (pickedDate != null && pickedDate != _selectedDate) {
                                      setState(() {
                                        _selectedDate = pickedDate;
                                        _applyFilters();
                                      });
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: Color(0xFF0A4B5E),
                                  ),
                                  label: Text(
                                    _selectedDate != null
                                        ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                        : 'Date',
                                    style: const TextStyle(
                                      color: Color(0xFF0A4B5E),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    padding: const EdgeInsets.all(5),
                                    minimumSize: const Size(0, 50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(
                                        color: Color(0xFFE0E3E7),
                                        width: 1,
                                      ),
                                    ),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Payment Method filter dropdown
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 4,
                                      color: Color(0x33000000),
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFE0E3E7),
                                        width: 1,
                                      ),
                                    ),
                                    child: DropdownButton<String>(
                                      value: _paymentMethodFilter,
                                      icon: const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: Color(0xFF0A4B5E),
                                        size: 20,
                                      ),
                                      elevation: 2,
                                      style: const TextStyle(
                                        color: Color(0xFF0A4B5E),
                                        fontWeight: FontWeight.w600,
                                      ),
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          _paymentMethodFilter = newValue;
                                          _applyFilters();
                                        });
                                      },
                                      items: _paymentMethodOptions.map<DropdownMenuItem<String>>((String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(value),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Billing Records section
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Billing Records header
                        const Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 16),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Billing Records',
                                style: TextStyle(
                                  color: Color(0xFF0A4B5E),
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Billing items
                        Column(
                          children: [
                            _filteredBillingWithStatusList.isEmpty
                                ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                'No billing records found.',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            )
                                : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _filteredBillingWithStatusList.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final billingWithStatus = _filteredBillingWithStatusList[index];
                                final billing = billingWithStatus.billing;

                                // Map billing status to color
                                Color statusColor;
                                switch (billingWithStatus.status.toLowerCase()) {
                                  case 'pending':
                                    statusColor = const Color(0xFFFF3B30);
                                    break;
                                  case 'paid':
                                    statusColor = const Color(0xFF34C759);
                                    break;
                                  default:
                                    statusColor = Colors.grey;
                                }

                                // Map payment method to color - handle null paymentMethod
                                final paymentMethod = billing.paymentMethod ?? 'Unknown';
                                Color paymentMethodColor;
                                switch (paymentMethod.toLowerCase()) {
                                  case 'credit card':
                                    paymentMethodColor = const Color(0xFFFF9500);
                                    break;
                                  case 'online transfer':
                                    paymentMethodColor = const Color(0xFF007AFF);
                                    break;
                                  case 'cash':
                                    paymentMethodColor = const Color(0xFF34C759);
                                    break;
                                  case 'debit card':
                                    paymentMethodColor = const Color(0xFF5856D6);
                                    break;
                                  default:
                                    paymentMethodColor = Colors.grey;
                                }

                                // Format date string
                                String dateString = billing.paymentDate != null
                                    ? '${billing.paymentDate!.day}/${billing.paymentDate!.month}/${billing.paymentDate!.year}'
                                    : 'No Payment Date';

                                return GestureDetector(
                                  onTap: () {
                                    _showBillingDetails(billingWithStatus);
                                  },
                                  child: _buildBillingItem(
                                    customerPhone: billingWithStatus.customerPhone,
                                    customerName: billingWithStatus.customerName,
                                    plate: billingWithStatus.plateNumber,
                                    status: billingWithStatus.status.toUpperCase(),
                                    statusColor: statusColor,
                                    paymentMethod: paymentMethod.toUpperCase(),
                                    paymentMethodColor: paymentMethodColor,
                                    amount: 'RM ${billingWithStatus.totalAmount.toStringAsFixed(2)}',
                                    date: dateString,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBillingItem({
    required String customerPhone,
    required String customerName,
    required String plate,
    required String status,
    required Color statusColor,
    required String paymentMethod,
    required Color paymentMethodColor,
    required String amount,
    required String date,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        boxShadow: const [
          BoxShadow(
            blurRadius: 6,
            color: Color(0x33000000),
            offset: Offset(0, 2),
          ),
        ],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E3E7), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Billing number
            Text(
              'Phone Number: $customerPhone',
              style: const TextStyle(
                color: Color(0xFF3A506B),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            // Customer details
            Text(
              customerName,
              style: const TextStyle(
                color: Color(0xFF3A506B),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Plate: $plate',
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Status: $status',
              style: TextStyle(
                color: statusColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            // Payment method section with different colors
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: paymentMethodColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: paymentMethodColor, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paymentMethod.isEmpty ? "NO PAYMENT YET" : paymentMethod,
                    style: TextStyle(
                      color: paymentMethodColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        amount,
                        style: const TextStyle(
                          color: Color(0xFF3A506B),
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        date,
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dialog for updating billing records (for PENDING status)
class UpdateBillingDialog extends StatefulWidget {
  final BillingWithStatus billingWithStatus;

  const UpdateBillingDialog({Key? key, required this.billingWithStatus}) : super(key: key);

  @override
  _UpdateBillingDialogState createState() => _UpdateBillingDialogState();
}

class _UpdateBillingDialogState extends State<UpdateBillingDialog> {
  final ImagePicker _picker = ImagePicker();
  XFile? _paymentProofImage;
  String? _selectedPaymentMethod;
  final TextEditingController _notesController = TextEditingController();
  final List<String> _paymentMethodOptions = [
    'Credit Card',
    'Online Transfer',
    'Cash',
    'Debit Card'
  ];

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      setState(() {
        _paymentProofImage = image;
      });
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  Future<void> _updateBilling() async {
    if (_paymentProofImage == null || _selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment proof and payment method are required')),
      );
      return;
    }

    try {
      // Update billing record in Firestore
      await FirebaseFirestore.instance
          .collection('billings')
          .doc(widget.billingWithStatus.billing.id)
          .update({
        'paymentMethod': _selectedPaymentMethod,
        'paymentDate': DateTime.now(),
        'notes': _notesController.text,
      });

      // Update invoice status to paid
      await FirebaseFirestore.instance
          .collection('invoices')
          .doc(widget.billingWithStatus.billing.invoiceID)
          .update({
        'status': 'paid',
      });

      // TODO: Upload payment proof image to storage and update the reference

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment updated successfully')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating payment: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'UPDATE PAYMENT',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4B5E),
                ),
              ),
              const SizedBox(height: 20),

              // Upload Payment Proof
              const Text(
                'Upload Payment Proof (Required*)',
                style: TextStyle(fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _paymentProofImage != null
                      ? Image.file(File(_paymentProofImage!.path), fit: BoxFit.cover)
                      : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload, size: 40, color: Color(0xFF0A4B5E)),
                      SizedBox(height: 8),
                      Text('Tap to upload image',
                        style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0A4B5E),
                      ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Payment Method
              const Text(
                'Payment Method:',
                style: TextStyle(fontWeight: FontWeight.bold,
                    fontSize: 16
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedPaymentMethod,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: _paymentMethodOptions.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedPaymentMethod = newValue;
                  });
                },
                hint: const Text('Select Payment Method'),
              ),
              const SizedBox(height: 20),

              // Billing Notes
              const Text(
                'Billing Notes: (Optional)',
                style: TextStyle(fontWeight: FontWeight.bold,
                    fontSize: 16
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  hintText: 'Add any notes about this payment',
                ),
              ),
              const SizedBox(height: 20),

              // Payment Summary
              const Text(
                'Payment Summary',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4B5E),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Payment Date',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A4B5E),
                          ),
                        ),
                        Text(
                          '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                          style: const TextStyle(fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF0A4B5E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Amount Paid',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A4B5E),
                          ),
                        ),
                        Text(
                          'RM ${widget.billingWithStatus.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF0A4B5E),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _updateBilling,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A4B5E),
                      ),
                      child: const Text(
                        'Update Payment',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Dialog for viewing billing details (for PAID status)
class BillingInfoDialog extends StatelessWidget {
  final BillingWithStatus billingWithStatus;

  const BillingInfoDialog({Key? key, required this.billingWithStatus}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final billing = billingWithStatus.billing;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PAYMENT DETAILS',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4B5E),
                ),
              ),
              const SizedBox(height: 20),

              // Customer Info
              Text(
                'Customer: ${billingWithStatus.customerName}',
                style: const TextStyle(fontWeight: FontWeight.bold,
                    fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              Text('Plate: ${billingWithStatus.plateNumber}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Payment Method
              Text(
                'Payment Method: ${billing.paymentMethod ?? 'Not specified'}',
                style: const TextStyle(fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 20),

              // Payment Summary
              const Text(
                'Payment Summary',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4B5E),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Payment Date',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A4B5E),
                          ),
                        ),
                        Text(
                          billing.paymentDate != null
                              ? '${billing.paymentDate!.day}/${billing.paymentDate!.month}/${billing.paymentDate!.year}'
                              : '-',
                          style: const TextStyle(fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Amount Paid',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A4B5E),
                          ),
                        ),
                        Text(
                          'RM ${billingWithStatus.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // // Notes (if any)
              // if (billing.notes != null && billing.notes!.isNotEmpty) ...[
              //   const Text(
              //     'Notes:',
              //     style: TextStyle(fontWeight: FontWeight.bold),
              //   ),
              //   const SizedBox(height: 8),
              //   Text(billing.notes!),
              //   const SizedBox(height: 20),
              // ],

              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A4B5E),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}