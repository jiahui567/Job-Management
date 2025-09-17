import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../Controller/invoices_controller.dart';
import '../../Controller/vehicle_controller.dart';


class INVInvDetailsWidget extends StatefulWidget {
  final String invoiceId;
  const INVInvDetailsWidget({super.key, required this.invoiceId});

  @override
  State<INVInvDetailsWidget> createState() => _INVInvDetailsWidgetState();
}

class _INVInvDetailsWidgetState extends State<INVInvDetailsWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final InvoiceService _invoicesController = InvoiceService();


  // Helper methods
  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonthName(date.month)} ${date.year}';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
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

  // Calculate totals from services data
  double calculateSubtotal(List<dynamic> services) {
    double total = 0.0;
    for (var service in services) {
      final parts = service['parts'] as List<dynamic>? ?? [];
      if (parts.isNotEmpty) {
        for (var partData in parts) {
          final lineTotal = (partData['lineTotal'] is num)
              ? (partData['lineTotal'] as num).toDouble()
              : double.tryParse(partData['lineTotal'].toString()) ?? 0.0;
          total += lineTotal;
        }
      } else {
        // If no parts, add the service price/grandTotal
        final serviceTotal = (service['grandTotal'] ?? service['price'] ?? service['amount'] ?? 0.0);
        total += (serviceTotal is num) ? serviceTotal.toDouble() : double.tryParse(serviceTotal.toString()) ?? 0.0;
      }
    }
    return total;
  }

  double calculateTaxAmount(List<dynamic> services) {
    double totalTax = 0.0;
    for (var service in services) {
      final taxAmount = (service['taxAmount'] ?? 0.0);
      totalTax += (taxAmount is num)
          ? taxAmount.toDouble() : double.tryParse(taxAmount.toString()) ?? 0.0;
    }
    return totalTax;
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
            'Invoice Details',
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
          child: StreamBuilder<Map<String, dynamic>>(
            stream: _invoicesController.streamInvoiceDetails(widget.invoiceId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('Invoice not found'));
              }

              final invoiceData = snapshot.data!;
              final invoice = invoiceData['invoice'];
              final customer = invoiceData['customer'];
              final vehicle = invoiceData['vehicle'];
              final services = invoiceData['services'] as List<dynamic>;

              // Extract data with fallbacks
              final customerName = customer['name'] ?? 'Unknown Customer';
              final customerPhone = customer['phone'] ?? 'N/A';
              final customerEmail = customer['email'] ?? 'N/A';

              final invoiceId = invoice['invoiceNumber'] ?? widget.invoiceId;
              final status = invoice['status'] ?? 'UNKNOWN';
              final dateIssued = invoice['invoiceDate'] != null
                  ? _formatDate((invoice['invoiceDate'] as Timestamp).toDate())
                  : 'No Date';

              final vehicleBrand = vehicle['brand'] ?? 'N/A';
              final plateNumber = vehicle['plateNumber'] ?? 'N/A';
              final vehicleModel = vehicle['model'] ?? 'N/A';


              return Padding(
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Invoice',
                                        style: TextStyle(
                                          color: Color(0xFF0A4D68),
                                          fontSize: 35,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(status),
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    child: Text(
                                      status.toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(thickness: 1, color: Color(0xFF0A4D68)),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'FROM',
                                          style: TextStyle(
                                            color: Color(0xFF0A4D68),
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'AutoCare Workshop Sdn Bhd',
                                          style: TextStyle(
                                            color: Color(0xFF0A4D68),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '123 Jalan Industri 4/2 Seksyen 4, Shah Alam 40000 Selangor',
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            height: 1.4,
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
                                        const Text(
                                          'BILL TO',
                                          style: TextStyle(
                                            color: Color(0xFF0A4D68),
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        _buildInfoRow('Customer Name :', customerName),
                                        const SizedBox(height: 12),
                                        _buildInfoRow('Customer Phone Number :', customerPhone),
                                        const SizedBox(height: 12),
                                        _buildInfoRow('Customer Email :', customerEmail),
                                        const SizedBox(height: 12),
                                        _buildInfoRow('Vehicle :', '$vehicleBrand $vehicleModel'),
                                        const SizedBox(height: 12),
                                        _buildInfoRow('Plate Number :', plateNumber),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Divider(thickness: 1, color: Color(0xFF0A4D68)),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'DATE ISSUED',
                                          style: TextStyle(
                                            color: Color(0xFF0A4D68),
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          dateIssued,
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                            fontSize: 18,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 4,
                              color: Color(0x1A000000),
                              offset: Offset(0.0, 2),
                            )
                          ],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              const Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Text(
                                    'Items/Services',
                                    style: TextStyle(
                                      color: Color(0xFF0A4D68),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    const Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            'ITEM',
                                            style: TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'QTY',
                                            style: TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'PRICE',
                                            style: TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'AMOUNT',
                                            style: TextStyle(
                                              color: Color(0xFF0A4D68),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(thickness: 1, color: Color(0xFF0A4D68)),
                                    const SizedBox(height: 8),


                                    // Display services
                                    if (services.isNotEmpty)
                                      ...services.expand((service) {
                                        final parts = service['parts'] as List<dynamic>? ?? [];
                                        final serviceType = service['serviceType'] ?? 'Service';
                                        final serviceDate = service['serviceDate'] != null
                                            ? _formatDate((service['serviceDate'] as Timestamp).toDate())
                                            : 'No Date';

                                        List<Widget> serviceWidgets = [];

                                        if (parts.isNotEmpty) {
                                          // Display individual parts
                                          serviceWidgets.addAll(parts.map((partData) {
                                            final partName = partData['partName'] ?? 'Unknown Part';
                                            final quantity = (partData['quantity'] is int)
                                                ? partData['quantity']
                                                : int.tryParse(partData['quantity'].toString()) ?? 0;
                                            final unitPrice = (partData['unitPrice'] is num)
                                                ? (partData['unitPrice'] as num).toDouble()
                                                : double.tryParse(partData['unitPrice'].toString()) ?? 0.0;
                                            final lineTotal = (partData['lineTotal'] is num)
                                                ? (partData['lineTotal'] as num).toDouble()
                                                : double.tryParse(partData['lineTotal'].toString()) ?? 0.0;

                                            return Column(
                                              children: [
                                                _buildInvoiceItem(
                                                  partName,
                                                  quantity.toString(),
                                                  'RM ${unitPrice.toStringAsFixed(2)}',
                                                  'RM ${lineTotal.toStringAsFixed(2)}',
                                                ),
                                                const Divider(thickness: 1, color: Color(0xFFE0E3E7)),
                                              ],
                                            );
                                          }).toList());
                                        } else {
                                          // If no parts, show the service as a single line item
                                          final serviceTotal = (service['grandTotal'] ?? service['partsTotal'] ?? 0.0);
                                          final serviceTotalAmount = (serviceTotal is num)
                                              ? serviceTotal.toDouble()
                                              : double.tryParse(serviceTotal.toString()) ?? 0.0;

                                          serviceWidgets.add(
                                            Column(
                                              children: [
                                                _buildInvoiceItem(
                                                  serviceType,
                                                  '1',
                                                  'RM ${serviceTotalAmount.toStringAsFixed(2)}',
                                                  'RM ${serviceTotalAmount.toStringAsFixed(2)}',
                                                ),
                                                const Divider(thickness: 1, color: Color(0xFFE0E3E7)),
                                              ],
                                            ),
                                          );
                                        }

                                        return serviceWidgets;
                                      }).toList(),

                                    // Fallback if no items found
                                    if (services.isEmpty)
                                      Padding(
                                        padding: EdgeInsets.symmetric(vertical: 16),
                                        child: Text(
                                          'No items or services found',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 4,
                              color: Color(0x1A000000),
                              offset: Offset(0.0, 2),
                            )
                          ],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              const Text(
                                'Invoice Summary',
                                style: TextStyle(
                                  color: Color(0xFF0A4D68),
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildSummaryRow('Subtotal', 'RM ${calculateSubtotal(services).toStringAsFixed(2)}'),
                              const SizedBox(height: 12),
                              _buildSummaryRow('Tax', 'RM ${calculateTaxAmount(services).toStringAsFixed(2)}'),
                              const Divider(thickness: 2, color: Color(0xFF0A4D68)),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'TOTAL',
                                    style: TextStyle(
                                      color: Color(0xFF0A4D68),
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'RM ${(calculateSubtotal(services) + calculateTaxAmount(services)).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Color(0xFF0A4D68),
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: () {
                          // Download functionality
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A4D68),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text('Download'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }


  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF0A4D68),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceItem(String itemName, String quantity, String price, String amount) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            itemName,
            style: const TextStyle(
              color: Color(0xFF2C3E50),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            quantity,
            style: const TextStyle(
              color: Color(0xFF2C3E50),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            price,
            style: const TextStyle(
              color: Color(0xFF2C3E50),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            amount,
            style: const TextStyle(
              color: Color(0xFF2C3E50),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF0A4D68),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF0A4D68),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}