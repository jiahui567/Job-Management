import 'dart:math';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
// import "package:flutter_animate/flutter_animate.dart";
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../Controller/invoices_controller.dart';
import '../../Model/invoices_model.dart';
import 'inv_invoiceDetails.dart';
import 'inv_viewBilling.dart';
import 'inv_viewInvoice.dart';

class INVDashboardWidget extends StatefulWidget {
  const INVDashboardWidget({super.key});

  static String routeName = 'INV_Dashboard';
  static String routePath = 'iNVDashboard';

  @override
  State<INVDashboardWidget> createState() => _INVDashboardWidgetState();
}

class _INVDashboardWidgetState extends State<INVDashboardWidget> with WidgetsBindingObserver{
  final InvoiceService _invoiceService = InvoiceService();
  List <Invoice> _recentInvoices = [];

  Map<String, dynamic> _dashboardStats = {};
  bool _isLoading = true;
  late FocusNode _focusNode;

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load both recent invoices and dashboard statistics
      final dashboardStats = await _invoiceService.getDashboardStats();

      setState(() {
        _dashboardStats = dashboardStats;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading dashboard data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focusNode = FocusNode();
    _loadDashboardData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDashboardData();
    }
  }

  @override
  void didPopNext() {
    _loadDashboardData();
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return const Color(0xFF34C759);
      case 'PENDING':
        return const Color(0xFFFF9F1C);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _formatCurrency(double amount) {
    return 'RM ${amount.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match match) => '${match[1]},',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFECEC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF021036),
        automaticallyImplyLeading: false,
        title: Text(
          'Invoice Dashboard',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        top: true,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              // First row of stats
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Earn container
                    Container(
                      width: MediaQuery.sizeOf(context).width * 0.44,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 4,
                            color: Color(0x3F14181B),
                            offset: Offset(0.0, 3),
                          )
                        ],
                        borderRadius: BorderRadius.circular(8),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(11),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Row(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 5),
                                  child: Text(
                                    '+ RM',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Color(0xFF34C759),
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(4, 8, 0, 3),
                                  child: Text(
                                    '${(_dashboardStats['totalEarnings'] ?? 0.0).toStringAsFixed(2)}',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Color(0xFF34C759),
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Text(
                              'Earn',
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                color: Color(0xFF0A4B5E),
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Total Invoice container
                    Container(
                      width: MediaQuery.sizeOf(context).width * 0.44,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 4,
                            color: Color(0x3F14181B),
                            offset: Offset(0.0, 3),
                          )
                        ],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Invoice:',
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                color: Color(0xFF0A4B5E),
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 12),
                              child: Text(
                                '${_dashboardStats['totalInvoices'] ?? 0}',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  color: Color(0xFF3A506B),
                                  fontSize: 27,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Second row of stats
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Total Paid container
                    Container(
                      width: MediaQuery.sizeOf(context).width * 0.44,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 4,
                            color: Color(0x3F14181B),
                            offset: Offset(0.0, 3),
                          )
                        ],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(11),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Paid:',
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                color: Color(0xFF0A4B5E),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                const Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 5),
                                  child: Text(
                                    'RM',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Color(0xFF0A4B5E),
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(4, 8, 0, 12),
                                  child: Text(
                                    '${(_dashboardStats['totalPaid'] ?? 0.0).toStringAsFixed(2)}',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Color(0xFF34C759),
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Total Pending container
                    Container(
                      width: MediaQuery.sizeOf(context).width * 0.44,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 4,
                            color: Color(0x3F14181B),
                            offset: Offset(0.0, 3),
                          )
                        ],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(11),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Pending:',
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                color: Color(0xFF0A4B5E),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                const Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 5),
                                  child: Text(
                                    'RM',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Color(0xFF0A4B5E),
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(4, 8, 0, 12),
                                  child: Text(
                                    '${(_dashboardStats['totalPending'] ?? 0.0).toStringAsFixed(2)}',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Color(0xFFFF3B30),
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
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

              // Action buttons row
              Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Container(
                            width: double.infinity,
                            height: 184,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A4B5E),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Invoices Overview',
                                    textAlign: TextAlign.start,
                                    style: GoogleFonts.notoSans(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      height: 1.5,
                                    ),
                                  ),
                                  Text(
                                    'View all invoices and manage',
                                    style: GoogleFonts.urbanist(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => const INVViewInvWidget()),
                                      );
                                      if (result == true) {
                                        _loadDashboardData();
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF5F5F5),
                                      foregroundColor: const Color(0xFF1C3F5C),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                                      minimumSize: const Size(0, 40),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: const Text('View',
                                        style: TextStyle(fontWeight: FontWeight.bold,)
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Container(
                            width: double.infinity,
                            height: 184,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A4B5E),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 10),
                                  Text(
                                    'Billing & Payments',
                                    textAlign: TextAlign.start,
                                    style: GoogleFonts.notoSans(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Track all payment status',
                                    style: GoogleFonts.urbanist(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => const INVViewBillingWidget()),
                                      );
                                      if (result == true) {
                                        _loadDashboardData();
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF5F5F5),
                                      foregroundColor: const Color(0xFF1C3F5C),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                                      minimumSize: const Size(0, 40),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: const Text('View', style: TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),


              // Recent Invoices section
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                         Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Recent Invoices',
                                style: TextStyle(
                                  color: Color(0xFF0A4B5E),
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        StreamBuilder<List<Map<String, dynamic>>>(
                            stream: _invoiceService.streamRecentInvoicesWithDetails(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return Center(
                                    child: CircularProgressIndicator());
                              }

                              if (snapshot.hasError) {
                                return Text('Error: ${snapshot.error}');
                              }

                              if(!snapshot.hasData || snapshot.data!.isEmpty) {
                                Padding(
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
                                        'No recent invoices found',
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

                              final invoicesData = snapshot.data!;

                              return ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: invoicesData.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final invoiceData = invoicesData[index];
                                  final invoice = invoiceData['invoice'];
                                  final customer = invoiceData['customer'];
                                  final vehicle = invoiceData['vehicle'];
                                  final invoiceId = invoiceData['invoiceId'];

                                  // Extract data with fallbacks
                                  final customerName = customer['name'] ?? 'Unknown Customer';
                                  final cusPhoneNum = customer['phone'] ?? 'No Phone Number';

                                  final carType = vehicle['carType'] ?? vehicle['model'] ?? 'Unknown Vehicle';
                                  final plateNumber = vehicle['plateNumber'] ?? 'No Plate';
                                  final status = invoice['status'] ?? 'UNKNOWN';
                                  final totalAmount = (invoice['totalAmount'] is int)
                                      ? (invoice['totalAmount'] as int).toDouble()
                                      : (invoice['totalAmount'] ?? 0.0).toDouble();
                                  final invoiceDate = invoice['invoiceDate'] != null
                                      ? (invoice['invoiceDate'] as Timestamp).toDate()
                                      : null;

                                  return GestureDetector(
                                    onTap: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => INVInvDetailsWidget(invoiceId: invoiceId),
                                        ),
                                      );
                                      if (result == true) {
                                        _loadDashboardData();
                                      }
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        boxShadow: const [
                                          BoxShadow(
                                            blurRadius: 6,
                                            color: Color(0x33000000),
                                            offset: Offset(0, 2),
                                          )
                                        ],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFFE0E3E7),
                                          width: 1,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsetsDirectional.fromSTEB(16, 5, 16, 16),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 10, 0),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text('Contact: $cusPhoneNum',
                                                    style: TextStyle(
                                                      color: Color(0xFF3A506B),
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 17,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 8),
                                                    child: Chip(
                                                      label: Text(status.toUpperCase(),
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.w600,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                      backgroundColor: _getStatusColor(status),
                                                      padding: const EdgeInsets.all(8),
                                                      shape: const StadiumBorder(),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 3),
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
                                                          'Name: $customerName',
                                                          style: TextStyle(
                                                            color: Color(0xFF3A506B),
                                                            fontWeight: FontWeight.w600,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Text(
                                                          'Car Type: $carType',
                                                          style: TextStyle(
                                                            color: Color(0xFF6B7280),
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Text(
                                                          'Plate: $plateNumber',
                                                          style: TextStyle(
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
                                                        _formatCurrency(totalAmount),
                                                        style: TextStyle(
                                                          color: Color(0xFF3A506B),
                                                          fontSize: 18,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        invoiceDate != null
                                                            ? DateFormat('dd/MM/yyyy').format(invoiceDate)
                                                            : 'No Date',
                                                        style: TextStyle(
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
                                    ),
                                  );
                                },
                              );
                            },
                        ),
                        const SizedBox(height: 8),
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
}