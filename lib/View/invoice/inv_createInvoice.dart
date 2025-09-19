import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Controller/invoices_controller.dart';

class INVCreateNewInvWidget extends StatefulWidget {
  const INVCreateNewInvWidget({super.key});

  @override
  State<INVCreateNewInvWidget> createState() => _INVCreateNewInvWidgetState();
}

class _INVCreateNewInvWidgetState extends State<INVCreateNewInvWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _carTypeController = TextEditingController();
  final TextEditingController _plateNumberController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _dateIssuedController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Store the selected service data
  Map<String, dynamic> _selectedServiceData = {};
  String? _selectedServiceId;
  String? _selectedServiceName;
  String? _selectedCustomerId;
  String? _selectedVehicleId;
  bool _isLoadingServices = false;
  bool _isSaving = false;

  final InvoiceService _invoiceService = InvoiceService();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _dateIssuedController.dispose();
    _dueDateController.dispose();
    _notesController.dispose();
    _carTypeController.dispose();
    _plateNumberController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _dateIssuedController.text = _formatDate(DateTime.now());
  }

  Future<void> _selectDueDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0A4D68),
              onPrimary: Colors.white,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dueDateController.text = _formatDate(picked);
      });
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  List<Map<String, dynamic>> _availableServices = [];

  Future<void> _loadAvailableServices() async {
    setState(() {
      _isLoadingServices = true;
    });

    try {
      final services = await _invoiceService.getServicesWithoutInvoice();
      setState(() {
        _availableServices = services;
        _isLoadingServices = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingServices = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading services: $e')),
      );
    }
  }

  Future<void> _onServiceSelected(String serviceId, String serviceName) async {
    try {
      BuildContext? dialogCtx;
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          dialogCtx = ctx;
          return Center(child: CircularProgressIndicator());
        },
      );

      // Get service details with customer and vehicle info
      final serviceDetails = await _invoiceService.getServiceWithDetails(serviceId);

      // Dismiss loading indicator
      if (dialogCtx != null && Navigator.canPop(dialogCtx!)) {
        Navigator.of(dialogCtx!).pop();
      }
      if (serviceDetails.isNotEmpty) {
        final serviceData = serviceDetails['service'] as Map<String, dynamic>;
        final vehicleData = serviceDetails['vehicle'] as Map<String, dynamic>;
        final customerData = serviceDetails['customer'] as Map<String, dynamic>;

        setState(() {
          _selectedServiceData = serviceDetails;
          _selectedServiceId = serviceId;
          _selectedServiceName = serviceName;
          _selectedCustomerId = customerData['id'] ?? '';
          _selectedVehicleId = serviceDetails['vehicleId'] ?? '';

          // Auto-populate vehicle fields
          _carTypeController.text = vehicleData['carType'] ?? vehicleData['model'] ?? '';
          _plateNumberController.text = vehicleData['plateNumber'] ?? '';

          // Auto-populate customer fields
          _nameController.text = customerData['name'] ?? '';
          _phoneController.text = customerData['phone'] ?? '';
          _emailController.text = customerData['email'] ?? '';

          print('Service Details: $serviceDetails');
          print('Customer Data: $customerData');
          print('Vehicle Data: $vehicleData');
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Service selected!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error loading service details'),
            backgroundColor: Colors.red,
          ),
        );
      }


    } catch (e) {
      Navigator.of(context).pop(); // Dismiss loading if still showing
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _showSelectServiceModal() async {
    await _loadAvailableServices();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 16,
                left: 16,
                right: 16,
              ),
              child: _isLoadingServices
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Select Service',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0A4D68),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_availableServices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No available services without invoice.'),
                    )
                  else
                    SizedBox(
                      height: 300, // Add height constraint
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _availableServices.length,
                        itemBuilder: (context, index) {
                          final service = _availableServices[index];
                          final serviceName = service['serviceType'] ?? 'Unnamed Service';
                          final serviceId = service['id'] as String;
                          final grandTotal = (service['grandTotal'] ?? 0.0).toDouble();
                          final plateNumber = service['plateNumber'] ?? 'Unknown Plate';

                          return Card(
                            child: ListTile(
                              title: Text(serviceName),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Car Plate: $plateNumber'),
                                  Text('Date: ${_formatDate((service['serviceDate'] as Timestamp).toDate())}'),
                                  Text('Amount: RM ${grandTotal.toStringAsFixed(2)}'),
                                ],
                              ),
                              trailing: Radio<String>(
                                value: serviceId,
                                groupValue: _selectedServiceId,
                                onChanged: (value) {
                                  setModalState(() {
                                    _selectedServiceId = value;
                                    _selectedServiceName = serviceName;
                                  });
                                },
                              ),
                              onTap: () {
                                setModalState(() {
                                  _selectedServiceId = serviceId;
                                  _selectedServiceName = serviceName;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _selectedServiceId == null
                        ? null
                        : () async {
                      Navigator.of(context).pop(); // Close modal first
                      await _onServiceSelected(_selectedServiceId!, _selectedServiceName!);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A4D68),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
                    child: const Text('Confirm'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  double _calculateTotal() {
    if (_selectedServiceData.isNotEmpty && _selectedServiceData['service'] != null) {
      final serviceData = _selectedServiceData['service'] as Map<String, dynamic>;
      return (serviceData['grandTotal'] ?? 0.0).toDouble();
    }
    return 0.0;
  }

  Future<void> _saveInvoice() async {
    // Validate required fields
    if (_selectedServiceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a service')),
      );
      return;
    }

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer name is required')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final totalAmount = _calculateTotal();

      // Get customer and vehicle data from the selected service
      final customerData = _selectedServiceData['customer'] as Map<String, dynamic>;
      final vehicleData = _selectedServiceData['vehicle'] as Map<String, dynamic>;

      // Create invoice with billing record
      final invoiceId = await _invoiceService.createInvoiceWithBilling(
        serviceId: _selectedServiceId!,
        customerId: _selectedCustomerId!,
        vehicleId: _selectedVehicleId!,
        totalAmount: totalAmount,
        customerData: customerData,
        vehicleData: vehicleData,
        notes: _notesController.text.trim(),
      );

      setState(() {
        _isSaving = false;
      });

      if (invoiceId != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invoice and billing record created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(); // Return to previous screen
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error creating invoice'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: const Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Create New Invoice',
            style: GoogleFonts.urbanist(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          elevation: 0,
        ),
        body: SafeArea(
          top: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 5,
                          color: Color(0x1A000000),
                          offset: Offset(0.0, 5),
                        )
                      ],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 10),
                                    child: Text(
                                      'New Invoice',
                                      style: TextStyle(
                                        color: Color(0xFF0A4D68),
                                        fontSize: 35,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      const Text(
                                        'Invoice ID',
                                        style: TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        _selectedServiceId != null
                                            ? '#${_selectedServiceId!.substring(0, 8)}'
                                            : '#Auto-generated',
                                        style: const TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Divider(thickness: 1, color: Color(0xFFE0E3E7)),
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        'FROM',
                                        style: TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      'AutoCare Workshop Sdn Bhd',
                                      style: TextStyle(
                                        color: Color(0xFF0A4D68),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        '123 Jalan Industri 4/2 Seksyen 4, Shah Alam 40000 Selangor',
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    // Service Selection Button
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: SizedBox(
                                        width: 350,
                                        child: ElevatedButton.icon(
                                          onPressed: _showSelectServiceModal,
                                          icon: const Icon(Icons.add_circle_outline),
                                          label: Text(
                                              _selectedServiceName == null
                                                  ? 'Select Service'
                                                  : 'Service: $_selectedServiceName'
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _selectedServiceId != null
                                                ? Colors.green
                                                : const Color(0xFF0A4D68),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            padding: const EdgeInsets.symmetric(vertical: 16),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 16),
                                      child: Text(
                                        'VEHICLE DETAILS',
                                        style: TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    // Car Type Field
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: SizedBox(
                                        width: 350,
                                        height: 70,
                                        child: TextFormField(
                                          controller: _carTypeController,
                                          readOnly: _selectedServiceId != null,
                                          decoration: InputDecoration(
                                            labelText: 'Car Type',
                                            labelStyle: const TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            hintText: 'Enter car type...',
                                            hintStyle: TextStyle(
                                              color: Colors.grey[500],
                                              fontWeight: FontWeight.w400,
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0xFF0A4D68),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0x00000000),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor: _selectedServiceId != null
                                                ? Colors.grey[200]
                                                : Colors.grey[50],
                                            contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Plate Number Field
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: SizedBox(
                                        width: 350,
                                        height: 70,
                                        child: TextFormField(
                                          controller: _plateNumberController,
                                          readOnly: _selectedServiceId != null,
                                          decoration: InputDecoration(
                                            labelText: 'Car Plate Number',
                                            labelStyle: const TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            hintText: 'Enter plate number...',
                                            hintStyle: TextStyle(
                                              color: Colors.grey[500],
                                              fontWeight: FontWeight.w400,
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0xFF0A4D68),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0x00000000),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor: _selectedServiceId != null
                                                ? Colors.grey[200]
                                                : Colors.grey[50],
                                            contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 16),
                                      child: Text(
                                        'BILL TO',
                                        style: TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    // Customer Name Field
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: SizedBox(
                                        width: 350,
                                        height: 60,
                                        child: TextFormField(
                                          controller: _nameController,
                                          readOnly: _selectedServiceId != null,
                                          decoration: InputDecoration(
                                            labelText: 'Customer Name',
                                            labelStyle: const TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            hintText: 'Enter name...',
                                            hintStyle: TextStyle(
                                              color: Colors.grey[500],
                                              fontWeight: FontWeight.w400,
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0xFF0A4D68),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0x00000000),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor: _selectedServiceId != null
                                                ? Colors.grey[200]
                                                : Colors.grey[50],
                                            contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Phone Number Field
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: SizedBox(
                                        width: 350,
                                        height: 60,
                                        child: TextFormField(
                                          controller: _phoneController,
                                          readOnly: _selectedServiceId != null,
                                          decoration: InputDecoration(
                                            labelText: 'Customer Phone Number',
                                            labelStyle: const TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            hintText: 'Enter phone number...',
                                            hintStyle: TextStyle(
                                              color: Colors.grey[500],
                                              fontWeight: FontWeight.w400,
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0xFF0A4D68),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0x00000000),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor: _selectedServiceId != null
                                                ? Colors.grey[200]
                                                : Colors.grey[50],
                                            contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Email Field
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: SizedBox(
                                        width: 350,
                                        height: 60,
                                        child: TextFormField(
                                          controller: _emailController,
                                          readOnly: _selectedServiceId != null,
                                          decoration: InputDecoration(
                                            labelText: 'Customer Email',
                                            labelStyle: const TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            hintText: 'Enter email address...',
                                            hintStyle: TextStyle(
                                              color: Colors.grey[500],
                                              fontWeight: FontWeight.w400,
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0xFF0A4D68),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0x00000000),
                                                width: 1.0,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor: _selectedServiceId != null
                                                ? Colors.grey[200]
                                                : Colors.grey[50],
                                            contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                                          ),
                                        ),
                                      ),
                                    ),

                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(thickness: 1, color: Color(0xFFE0E3E7)),
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        'DATE ISSUED',
                                        style: TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 350,
                                      height: 50,
                                      child: TextFormField(
                                        controller: _dateIssuedController,
                                        readOnly: true,
                                        decoration: InputDecoration(
                                          hintText: 'Select date',
                                          hintStyle: TextStyle(
                                            color: Colors.grey[500],
                                            fontWeight: FontWeight.w200,
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                              color: Color(0xFF0A4D68),
                                              width: 1.0,
                                            ),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                              color: Color(0x00000000),
                                              width: 1.0,
                                            ),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          filled: true,
                                          fillColor: Colors.grey[200],
                                          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                  ],
                                ),
                              ),
                            ],
                          ),

                          const Divider(thickness: 1, color: Color(0xFFE0E3E7)),

                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        'Items/Services',
                                        style: TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[50],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFF0A4D68),
                                          width: 1,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            const Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  'ITEM',
                                                  style: TextStyle(
                                                    color: Color(0xFF0A4D68),
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Text(
                                                  'AMOUNT',
                                                  style: TextStyle(
                                                    color: Color(0xFF0A4D68),
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const Divider(thickness: 1, color: Color(0xFFE0E3E7)),

                                            // Service Item Display
                                            if (_selectedServiceData.isNotEmpty) ...[
                                              Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          _selectedServiceName ?? 'Selected Service',
                                                          style: const TextStyle(
                                                            color: Color(0xFF2C3E50),
                                                            fontSize: 15,
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                        Text(
                                                          'RM ${_calculateTotal().toStringAsFixed(2)} × 1',
                                                          style: TextStyle(
                                                            color: Colors.grey[600],
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.w400,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Text(
                                                    'RM ${_calculateTotal().toStringAsFixed(2)}',
                                                    style: const TextStyle(
                                                      color: Color(0xFF2C3E50),
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const Divider(thickness: 1, color: Color(0xFFE0E3E7)),
                                            ] else ...[
                                              Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 20),
                                                child: Text(
                                                  'No service selected',
                                                  style: TextStyle(
                                                    color: Colors.grey[600],
                                                    fontSize: 14,
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                ),
                                              ),
                                            ],

                                            // Total Section
                                            Padding(
                                              padding: const EdgeInsets.only(top: 8),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  const SizedBox(), // Empty space
                                                  Text(
                                                    'TOTAL: RM ${_calculateTotal().toStringAsFixed(2)}',
                                                    style: const TextStyle(
                                                      color: Color(0xFF0A4D68),
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Notes Section
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        'Notes',
                                        style: TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[50],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFF0A4D68),
                                          width: 1,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: TextFormField(
                                          controller: _notesController,
                                          maxLines: 3,
                                          decoration: const InputDecoration.collapsed(
                                            hintText: 'Add notes here...',
                                            hintStyle: TextStyle(
                                              color: Color(0xFF7B8794),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          style: const TextStyle(
                                            color: Color(0xFF2C3E50),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Action Buttons
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ElevatedButton(
                                onPressed: _isSaving ? null : () {
                                  Navigator.of(context).pop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey[300],
                                  foregroundColor: const Color(0xFF0A4D68),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                ),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: _isSaving ? null : _saveInvoice,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0A4D68),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                                    : const Text('Save Invoice'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}