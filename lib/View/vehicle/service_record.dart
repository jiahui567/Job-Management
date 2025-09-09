import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../Controller/vehicleService_controller.dart';
import 'dart:typed_data';
import 'dart:convert';

class VMServiceRecordWidget extends StatefulWidget {
  final String serviceId;
  const VMServiceRecordWidget({super.key, required this.serviceId});

  @override
  State<VMServiceRecordWidget> createState() => _VMServiceRecordWidgetState();
}

class _VMServiceRecordWidgetState extends State<VMServiceRecordWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final _serviceController = VehicleServiceController();

  late final Future<Map<String, dynamic>> _loadService;
  final _dateFmt = DateFormat('MMM d, yyyy');
  final _money = NumberFormat.currency(symbol: 'RM ');

  @override
  void initState() {
    super.initState();
    _loadService = _serviceController.fetchServiceBundle(widget.serviceId);
  }

  @override
  void dispose() {
    super.dispose();
  }

  DateTime? _toDate(dynamic v) {
    if (v == null) return null;
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return null;
  }

  int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }

  double _asDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Color(0xFFEFECEC),
        appBar: AppBar(
          backgroundColor: Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            iconSize: 60,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFFFAF6F4),
              size: 30,
            ),
            onPressed: () async {
              Navigator.pop(context);
            },
          ),
          title: Text(
            'Service Record',
            style: GoogleFonts.urbanist(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: Color(0xFFfaf6f4),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 2,
        ),
        body: SafeArea(
          child: FutureBuilder<Map<String, dynamic>>(
            future: _loadService,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text('Failed to load: ${snap.error}'));
              }
              if (!snap.hasData) {
                return const Center(child: Text('Service not found'));
              }

              final service = snap.data!['service'] as Map<String, dynamic>;
              final vehicle = snap.data!['vehicle'] as Map<String, dynamic>?;
              final customer = snap.data!['customer'] as Map<String, dynamic>?;

              final String plate = (vehicle?['plateNumber'] ?? '-') as String;
              final String vin = (vehicle?['vin'] ?? '-') as String;
              final String makeModel =
                  '${vehicle?['year'] ?? ''} ${vehicle?['brand'] ?? ''} ${vehicle?['model'] ?? ''}'
                      .trim();
              final String customerName =
                  (customer?['name'] ?? customer?['fullName'] ?? '-') as String;

              final String serviceType =
                  (service['serviceType'] ?? '-') as String;
              final DateTime? serviceDate = _toDate(service['serviceDate']);
              final int mileage = _asInt(service['mileage']);
              final String docNo =
                  (service['docNo'] ?? snap.data!['serviceId']) as String;
              Uint8List? bytes;
              final String? b64 = service['attachmentB64'] as String?;
              if (b64 != null && b64.isNotEmpty) {
                try {
                  bytes = Uint8List.fromList(base64Decode(b64));
                } catch (_) {
                  // If someone saved an array of ints instead of base64 by mistake
                  final raw = service['attachmentB64'];
                  if (raw is List) {
                    try { bytes = Uint8List.fromList(raw.cast<int>()); } catch (_) {}
                  }
                }
              }
              final String? mime = service['attachmentMime'] as String?;
              // parts list
              final List<Map<String, dynamic>> parts =
                  (service['parts'] as List?)
                      ?.map((e) => Map<String, dynamic>.from(e as Map))
                      .toList() ??
                  [];


              double partsTotal =
                  _asDouble(service['partsTotal'] ?? 0) == 0 && parts.isNotEmpty
                  ? parts.fold<double>(
                      0.0,
                      (s, p) =>
                          s +
                          (_asDouble(p['lineTotal']) != 0
                              ? _asDouble(p['lineTotal'])
                              : _asDouble(p['unitPrice']) *
                                    _asInt(p['quantity'])),
                    )
                  : _asDouble(service['partsTotal'] ?? 0.0);

              final double taxRate = _asDouble(service['taxRate'] ?? 0.06);
              double taxAmount = _asDouble(
                service['taxAmount'] ?? (partsTotal * taxRate),
              );
              double grandTotal = _asDouble(
                service['grandTotal'] ?? (partsTotal + taxAmount),
              );

              return SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),


                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF021036),
                            width: 1.5,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Registration No.',
                                          style: GoogleFonts.notoSans(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          plate,
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF101518,
                                                  ),
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: const Color(0x4F507583),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.directions_car_rounded,
                                      color: Color(0xFF507583),
                                      size: 32,
                                    ),
                                  ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Divider(
                                  color: Color(0xFFEDE8DF),
                                  height: 1,
                                  thickness: 1,
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Customer Name',
                                          style: GoogleFonts.notoSans(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          customerName,
                                          style: GoogleFonts.notoSans(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF101518,
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Service Date',
                                          style: GoogleFonts.notoSans(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          serviceDate != null
                                              ? _dateFmt.format(serviceDate)
                                              : '-',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF101518,
                                                  ),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Icon(
                                      Icons.info_outline,
                                      size: 20,
                                      color: Color(0xFF57636C),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      makeModel.isEmpty
                                          ? 'VIN: $vin'
                                          : '$makeModel • VIN: $vin',
                                      style: GoogleFonts.notoSans(
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              color: const Color(0xFF57636C),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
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

                    // ---- Service Details ----
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Service Details',
                          style: GoogleFonts.urbanist(
                            textStyle: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  color: const Color(0xFF101518),
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF021036),
                            width: 1.5,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Document No.",
                                          style: GoogleFonts.notoSans(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          docNo,
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF101518,
                                                  ),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Service Type',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: const Color(0x4F507583),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          child: Text(
                                            serviceType,
                                            style: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                    color: const Color(
                                                      0xFF507583,
                                                    ),
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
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
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Current Mileage",
                                          style: GoogleFonts.notoSans(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "$mileage km",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF101518,
                                                  ),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Next Service Due',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          service['nextServiceDue']
                                                  ?.toString() ??
                                              '-',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF101518,
                                                  ),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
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
                    ),

                    // ---- Parts & Services ----
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Parts & Services',
                          style: GoogleFonts.urbanist(
                            textStyle: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  color: const Color(0xFF101518),
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: parts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final p = parts[i];
                          final String name = (p['partName'] ?? '-') as String;
                          final String partId = (p['partId'] ?? '-') as String;
                          final int qty = _asInt(p['quantity']);
                          final double price = _asDouble(p['unitPrice']);
                          final double lineTotal = _asDouble(
                            p['lineTotal'] ?? (price * qty),
                          );

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFF021036),
                                width: 1.4,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        name,
                                        style: GoogleFonts.notoSans(
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                color: Colors.black,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        _money.format(lineTotal),
                                        style: GoogleFonts.notoSans(
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                color: const Color(0xFF021036),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Unit ${_money.format(price)} • Qty: $qty',
                                    style: GoogleFonts.notoSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: const Color(0xFF57636C),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Part #: $partId',
                                    style: GoogleFonts.notoSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: const Color(0xFF57636C),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height:16),
                    if (bytes != null && bytes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF021036), width: 1.5),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Attachment',
                                  style: GoogleFonts.urbanist(
                                    textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      color: const Color(0xFF101518),
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      barrierColor: Colors.black,
                                      builder: (_) => Dialog(
                                        insetPadding: EdgeInsets.zero,
                                        backgroundColor: Colors.black,
                                        child: InteractiveViewer(
                                          minScale: 0.5,
                                          maxScale: 5,
                                          child: Center(
                                            child: Image.memory(bytes!, fit: BoxFit.contain),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(maxHeight: 1280,maxWidth: 1280), // adjust as you like
                                          child: Image.memory(
                                            bytes,
                                            fit: BoxFit.contain,
                                            width: double.infinity,
                                            gaplessPlayback: true,
                                            filterQuality: FilterQuality.high,
                                          ),
                                        ),
                                      )
                                  ),
                                )

                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    // ---- Totals ----
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0x4F507583),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF507583),
                            width: 2,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Subtotal",
                                    style: GoogleFonts.notoSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: const Color(0xFF57636C),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tax (${(taxRate * 100).toStringAsFixed(0)}%)',
                                    style: GoogleFonts.notoSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: const Color(0xFF57636C),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: Divider(
                                      height: 1,
                                      color: Color(0xFFEDE8DF),
                                    ),
                                  ),
                                  Text(
                                    'Total Amount',
                                    style: GoogleFonts.notoSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: const Color(0xFF507583),
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _money.format(partsTotal),
                                    style: GoogleFonts.notoSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: const Color(0xFF57636C),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _money.format(taxAmount),
                                    style: GoogleFonts.notoSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: const Color(0xFF57636C),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: Divider(
                                      height: 1,
                                      color: Color(0xFFEDE8DF),
                                    ),
                                  ),
                                  Text(
                                    _money.format(grandTotal),
                                    style: GoogleFonts.notoSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: Colors.black,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700,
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

                    // ---- Notes (optional) ----
                    if ((service['remarks'] ?? '').toString().trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0x4D928163),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Icon(
                                        Icons.info_outlined,
                                        color: Color(0xFF928163),
                                        size: 20,
                                      ),
                                    ),
                                    Text(
                                      'Service Notes',
                                      style: GoogleFonts.notoSans(
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              color: const Color(0xFF928163),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  (service['remarks'] ?? '') as String,
                                  style: GoogleFonts.notoSans(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: const Color(0xFF57636C),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
