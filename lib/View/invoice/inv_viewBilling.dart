import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:path/path.dart' as path;
import 'package:mime/mime.dart';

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
    final filtered = _billingService.filterAndSortBillingsWithStatus(
      billingsWithStatus: _billingWithStatusList,
      searchQuery: _searchController.text.trim(),
      paymentMethodFilter: _paymentMethodFilter,
      selectedDate: _selectedDate,
    );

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
        return UpdateBillingDialog(billingWithStatus: billingWithStatus,
        onPaymentUpdated: (){
          _loadBillingsWithStatus();
          },
        );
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
                              hintText: 'Search by Contact, Name, or Plate',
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
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                },
                              )
                                  : const Icon(Icons.search),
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
                                  icon: Icon(
                                    _selectedDate != null ? Icons.event : Icons.calendar_today,
                                    size: 15,
                                    color: const Color(0xFF0A4B5E),
                                  ),
                                  label: Text(
                                    _selectedDate != null
                                        ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                        : 'Date',
                                    style: const TextStyle(
                                      color: Color(0xFF0A4B5E),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _selectedDate != null
                                        ? const Color(0xFFE3F2FD)
                                        : Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                    minimumSize: const Size(80, 50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                        color: _selectedDate != null
                                            ? const Color(0xFF0A4B5E)
                                            : const Color(0xFFE0E3E7),
                                        width: 1,
                                      ),
                                    ),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ),

                            // Clear date filter if date is selected
                            if (_selectedDate != null) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedDate = null;
                                    _applyFilters();
                                  });
                                },
                                icon: const Icon(Icons.clear, size: 18),
                                color: Colors.red,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                              ),
                            ],
                            const SizedBox(width: 8),

                            // Payment Method filter dropdown
                            Container(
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
                                  padding: const EdgeInsets.symmetric(horizontal: 15),
                                  decoration: BoxDecoration(
                                    color: _paymentMethodFilter != 'Payment Method'
                                        ? const Color(0xFFE3F2FD)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _paymentMethodFilter != 'Payment Method'
                                          ? const Color(0xFF0A4B5E)
                                          : const Color(0xFFE0E3E7),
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

                            // Results count and clear filters
                            if (_searchController.text.isNotEmpty ||
                                _paymentMethodFilter != 'Payment Method' ||
                                _selectedDate != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Row(
                                  children: [
                                    Text(
                                      'Showing ${_filteredBillingWithStatusList.length} of ${_billingWithStatusList.length} records',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _searchController.clear();
                                          _paymentMethodFilter = 'Payment Method';
                                          _selectedDate = null;
                                          _applyFilters();
                                        });
                                      },
                                      child: const Text(
                                        'Clear All',
                                        style: TextStyle(
                                          color: Color(0xFF0A4B5E),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            _filteredBillingWithStatusList.isEmpty
                                ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                'No billing records found.',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w500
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
  final VoidCallback onPaymentUpdated;

  const UpdateBillingDialog({
    Key? key,
    required this.billingWithStatus,
    required this.onPaymentUpdated
  }) : super(key: key);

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

  Future<void> _showImageSourceDialog() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Picture'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _paymentProofImage = image;
          _imageSizeFactor = 1.0;
        });
      }
    } catch (e) {
      print('Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  //////////////////////////////////////////////////Add Image

  // Read bytes from file
  Future<Uint8List> _readBytes(File file) async {
    try {
      return await file.readAsBytes();
    } catch (e) {
      print('Error reading file bytes: $e');
      throw Exception('Failed to read image file');
    }
  }

// Convert image to base64 instead of uploading to Firebase Storage
  Future<Map<String, String>?> _convertImageToBase64() async {
    if (_paymentProofImage == null) return null;

    try {
      final File imageFile = File(_paymentProofImage!.path);

      // Check if file exists
      if (!await imageFile.exists()) {
        throw Exception('Image file not found: ${imageFile.path}');
      }

      // Read bytes from file
      final Uint8List bytes = await _readBytes(imageFile);

      // Check file size (Firestore has 1 MiB limit, base64 adds ~33% overhead)
      if (bytes.lengthInBytes > 700 * 1024) {
        throw Exception('Image too large for Firestore document (~>700KB). Please use a smaller image.');
      }

      // Get MIME type
      final String? mimeType = lookupMimeType(_paymentProofImage!.path, headerBytes: bytes);

      // Encode to base64
      final String base64String = base64Encode(bytes);

      return {
        'base64': base64String,
        'mimeType': mimeType ?? 'image/jpeg',
        'fileName': path.basename(_paymentProofImage!.path),
      };

    } catch (e) {
      print('Error converting image to base64: $e');
      rethrow;
    }
  }

  Future<void> _updateBilling() async {
    // Validate required fields
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a payment method'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_paymentProofImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload payment proof'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Updating payment...'),
              ],
            ),
          ),
        );
      },
    );

    try {
      // Get the billing document ID
      final billingId = widget.billingWithStatus.billing.id;
      final invoiceId = widget.billingWithStatus.billing.invoiceID;

      // Convert image to base64 instead of uploading to storage
      Map<String, String>? imageData = await _convertImageToBase64();

      if (imageData == null) {
        // Close loading dialog
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to process payment proof. Please try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // Prepare the update data for billing
      Map<String, dynamic> billingUpdateData = {
        'paymentMethod': _selectedPaymentMethod,
        'paymentDate': Timestamp.fromDate(DateTime.now()),
        'status': 'paid',
        'paymentImg': imageData['base64'],
      };

      // Add notes if provided
      if (_notesController.text.isNotEmpty) {
        billingUpdateData['billingNotes'] = _notesController.text;
      }

      // Update billing record
      await FirebaseFirestore.instance
          .collection('billing')
          .doc(billingId)
          .update(billingUpdateData);

      // Update invoice status to 'paid'
      await FirebaseFirestore.instance
          .collection('invoices')
          .doc(invoiceId)
          .update({
        'status': 'paid',
        'lastUpdated': Timestamp.fromDate(DateTime.now()),
      });

      widget.onPaymentUpdated();

      // Close loading dialog
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment updated successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      // Close the update dialog
      Navigator.of(context).pop();

    } catch (e) {
      // Close loading dialog if still open
      Navigator.of(context).pop();

      // Show detailed error message
      String errorMessage = 'Error updating payment';
      if (e is FirebaseException) {
        errorMessage = 'Firebase Error: ${e.code} - ${e.message}';
      } else {
        errorMessage = 'Error: ${e.toString()}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );

      print('Error updating billing: $e');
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

              Column(
                children: [
                  GestureDetector(
                    onTap: _showImageSourceDialog,
                    child: Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _paymentProofImage != null
                          ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_paymentProofImage!.path),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                          // View full image button
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () {
                                _showFullImage(context);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.fullscreen,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                          : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt,
                              size: 40,
                              color: Color(0xFF0A4B5E)
                          ),
                          SizedBox(height: 8),
                          Text('Tap to upload image',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0A4B5E),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text('(Gallery or Camera)',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                ],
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

  double _imageSizeFactor = 1.0;

  void _showFullImage(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.file(File(_paymentProofImage!.path)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


}

// Helper method to display base64 image (for the view dialog)
Widget buildBase64Image(String base64String, {
  BoxFit fit = BoxFit.cover,
  double? width,
  double? height,
}) {
  try {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.memory(
        base64Decode(base64String),
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: const Center(
              child: Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 40,
              ),
            ),
          );
        },
      ),
    );
  } catch (e) {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(
          Icons.error_outline,
          color: Colors.red,
          size: 40,
        ),
      ),
    );
  }
}

void _showFullBase64Image(BuildContext context, String base64String) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.9,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Payment Proof',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: const EdgeInsets.all(20),
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: buildBase64Image(
                      base64String,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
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

              // Payment Proof (if available) - ADD THIS SECTION
              if (billing.paymentImg != null && billing.paymentImg!.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text(
                  'Payment Proof',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A4B5E),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Stack(
                    children: [
                      // Base64 image with proper styling
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: buildBase64Image(
                          billing.paymentImg!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                      // View full image button
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () {
                            _showFullBase64Image(context, billing.paymentImg!);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.fullscreen,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Notes (if any)
              if (billing.billingNotes != null && billing.billingNotes!.isNotEmpty) ...[
                const Text(
                  'Notes:',
                  style: TextStyle(fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(billing.billingNotes!,
                    style: TextStyle(
                      fontSize: 18,
                    ),
                ),
                const SizedBox(height: 20),
              ],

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