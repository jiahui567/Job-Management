import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'inv_createInvoice.dart';
import 'inv_invoiceDetails.dart'; // Import the details page
import '../../Controller/invoices_controller.dart'; // Import your controller

class INVViewInvWidget extends StatefulWidget {
  const INVViewInvWidget({super.key});

  static String routeName = 'INV_ViewInv';
  static String routePath = 'iNVViewInv';

  @override
  State<INVViewInvWidget> createState() => _INVViewInvWidgetState();
}

class _INVViewInvWidgetState extends State<INVViewInvWidget> {
  final TextEditingController _searchController = TextEditingController();
  String? _sortValue = 'Sort By';
  String _statusFilter = 'Status';
  DateTime? _selectedDate;
  String _searchQuery = '';

  final InvoiceService _invoiceController = InvoiceService();

  // Options for dropdowns
  final List<String> _sortOptions = [
    'Sort By',
    'Customer Name A-Z',
    'Customer Name Z-A',
    'Amount High to Low',
    'Amount Low to High',
  ];

  final List<String> _statusOptions = ['Status', 'Paid', 'Pending'];

  @override
  void initState() {
    super.initState();
    // Add listener to search controller
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          onPressed: () async{
            Navigator.of(context).pop(true);
          },
        ),
        title: Text(
          'Invoices Overview',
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
                              hintText: 'Search by Name, Contact, or Plate',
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
                              suffixIcon: _searchQuery.isNotEmpty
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
                            // Sort By dropdown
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFE0E3E7),
                                        width: 1,
                                      ),
                                    ),
                                    child: DropdownButton<String>(
                                      value: _sortValue,
                                      isExpanded: true,
                                      icon: const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: Color(0xFF0A4B5E),
                                        size: 24,
                                      ),
                                      elevation: 2,
                                      style: const TextStyle(
                                        color: Color(0xFF0A4B5E),
                                      ),
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          _sortValue = newValue;
                                        });
                                      },
                                      items: _sortOptions.map<DropdownMenuItem<String>>((String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(
                                            value,
                                            style: const TextStyle(
                                              color: Color(0xFF0A4B5E),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Date filter button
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
                                  if (pickedDate != null) {
                                    setState(() {
                                      _selectedDate = pickedDate;
                                    });
                                  }
                                },
                                icon: Icon(
                                  _selectedDate != null ? Icons.event : Icons.calendar_today,
                                  size: 16,
                                  color: const Color(0xFF0A4B5E),
                                ),
                                label: Text(
                                  _selectedDate != null
                                      ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                      : 'Date',
                                  style: const TextStyle(
                                    color: Color(0xFF0A4B5E),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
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

                            // Clear date filter if date is selected
                            if (_selectedDate != null) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedDate = null;
                                  });
                                },
                                icon: const Icon(Icons.clear, size: 18),
                                color: Colors.red,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                              ),
                            ],
                            const SizedBox(width: 8),

                            // Status filter dropdown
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusFilter != 'Status'
                                        ? const Color(0xFFE3F2FD)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _statusFilter != 'Status'
                                          ? const Color(0xFF0A4B5E)
                                          : const Color(0xFFE0E3E7),
                                      width: 1,
                                    ),
                                  ),
                                  child: DropdownButton<String>(
                                    value: _statusFilter,
                                    icon: const Icon(
                                      Icons.filter_list,
                                      color: Color(0xFF0A4B5E),
                                      size: 16,
                                    ),
                                    elevation: 2,
                                    style: const TextStyle(
                                      color: Color(0xFF0A4B5E),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onChanged: (String? newValue) {
                                      setState(() {
                                        _statusFilter = newValue!;
                                      });
                                    },
                                    items: _statusOptions
                                        .map<DropdownMenuItem<String>>((String value) {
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

              // Invoices list section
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
                        // Invoices header
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(5, 0, 0, 16),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Invoices',
                                style: TextStyle(
                                  color: Color(0xFF0A4B5E),
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              // Add Invoice Button
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const INVCreateNewInvWidget()),
                                  );
                                },
                                icon: const Icon(
                                  Icons.post_add_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFF0A4B5E),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: const EdgeInsets.all(13),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // StreamBuilder for invoices
                        StreamBuilder<List<Map<String, dynamic>>>(
                          key: ValueKey('${_searchQuery}_${_statusFilter}_${_selectedDate}'),
                          stream: _invoiceController.streamAllInvoicesWithDetails(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            if (snapshot.hasError) {
                              return Text('Error: ${snapshot.error}');
                            }

                            if (!snapshot.hasData || snapshot.data!.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.all(32),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.receipt_long,
                                      size: 64,
                                      color: Color(0xFF6B7280),
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'No invoices found',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            // Apply filters and sorting
                            final allInvoices = snapshot.data!;
                            final filteredInvoices = _invoiceController.filterAndSortInvoices(
                              invoices: allInvoices,
                              searchQuery: _searchQuery,
                              sortValue: _sortValue,
                              statusFilter: _statusFilter,
                              selectedDate: _selectedDate,
                            );

                            if (filteredInvoices.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.all(32),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: 64,
                                      color: Color(0xFF6B7280),
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'No invoices match your filters',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return Column(
                              children: [
                                // Results count
                                if (_searchQuery.isNotEmpty || _statusFilter != 'Status' || _selectedDate != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Showing ${filteredInvoices.length} of ${allInvoices.length} invoices',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const Spacer(),
                                        if (_searchQuery.isNotEmpty || _statusFilter != 'Status' || _selectedDate != null)
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                _searchController.clear();
                                                _searchQuery = '';
                                                _statusFilter = 'Status';
                                                _selectedDate = null;
                                                _sortValue = 'Sort By';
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

                                // Invoice list
                                ...filteredInvoices.map((invoiceData) {
                                  final invoice = invoiceData['invoice'];
                                  final customer = invoiceData['customer'];
                                  final vehicle = invoiceData['vehicle'];
                                  final invoiceId = invoiceData['invoiceId'];

                                  // Extract data with fallbacks
                                  final customerName = customer['name'] ?? 'Unknown Customer';
                                  final customerContact = customer['phone'] ?? 'Unknown Contact';
                                  final carType = vehicle['carType'] ?? vehicle['model'] ?? 'Unknown Vehicle';
                                  final plateNumber = vehicle['plateNumber'] ?? 'No Plate';
                                  final status = invoice['status'] ?? 'UNKNOWN';
                                  final totalAmount = invoice['totalAmount'] ?? 0.0;
                                  final invoiceDate = invoice['invoiceDate'] != null
                                      ? (invoice['invoiceDate'] as Timestamp).toDate()
                                      : null;

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => INVInvDetailsWidget(invoiceId: invoiceId),
                                          ),
                                        );
                                      },
                                      child: _buildInvoiceItem(
                                        invoiceNumber: invoiceId.substring(0, invoiceId.length > 8 ? 8 : invoiceId.length),
                                        customerName: customerName,
                                        customerContact: customerContact,
                                        carType: carType,
                                        plate: plateNumber,
                                        amount: 'RM ${totalAmount.toStringAsFixed(2)}',
                                        date: invoiceDate != null
                                            ? '${invoiceDate.day}/${invoiceDate.month}/${invoiceDate.year}'
                                            : 'No Date',
                                        status: status,
                                        statusColor: _getStatusColor(status),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ],
                            );
                          },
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return const Color(0xFF34C759);
      case 'pending':
        return const Color(0xFFFF9F1C);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Widget _buildInvoiceItem({
    required String invoiceNumber,
    required String customerContact,
    required String customerName,
    required String carType,
    required String plate,
    required String amount,
    required String date,
    required String status,
    required Color statusColor,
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
          children: [
            // Invoice header with number and status
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Contact: $customerContact',
                    style: const TextStyle(
                      color: Color(0xFF3A506B),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Invoice details
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customerName,
                          style: const TextStyle(
                            color: Color(0xFF3A506B),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Car Type: $carType',
                          style: const TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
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
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        amount,
                        style: const TextStyle(
                          color: Color(0xFF3A506B),
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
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