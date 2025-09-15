import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_flow/View/vehicle/service_record.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class VMServiceHistoryWidget extends StatefulWidget {
  final String vehicleId;
  const VMServiceHistoryWidget({super.key, required this.vehicleId});

  @override
  State<VMServiceHistoryWidget> createState() => _VMServiceHistoryWidgetState();
}

class _VMServiceHistoryWidgetState extends State<VMServiceHistoryWidget> {
  final _dateFmt = DateFormat('MMM d, yyyy');
  final _money = NumberFormat.currency(symbol: 'RM ');
  final scaffoldKey = GlobalKey<ScaffoldState>();
  late final Future<DocumentSnapshot<Map<String, dynamic>>> _vehicleFuture;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _servicesStream;
  @override
  void initState() {
    super.initState();
    _vehicleFuture = FirebaseFirestore.instance
        .collection('vehicles')
        .doc(widget.vehicleId)
        .get();

    _servicesStream = FirebaseFirestore.instance
        .collection('services')
        .where('vehicleId', isEqualTo: widget.vehicleId)
        .orderBy('serviceDate', descending: true)
        .snapshots();
  }

  @override
  void dispose() {

    super.dispose();
  }

  Widget _infoCard({
    required String title,
    required List<String> subtitleLines,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF021036)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Color(0x1A000000),
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...subtitleLines.map((s) => Text(s)).toList(),
        ],
      ),
    );
  }

  Widget _vehicleCard(Map<String, dynamic> v) {
    Uint8List? bytes;
    final String? base64Image = v['photoBase64'];
    if (base64Image != null && base64Image.isNotEmpty) {
      try {
        bytes = base64Decode(base64Image);
      } catch (e) {
        debugPrint("Error decoding vehicle photo: $e");
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF021036), width: 1.8),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Color(0x1A000000),
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 120,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E3E7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: (bytes != null)
                    ? Image.memory(
                  bytes,
                  width: 120,
                  height: 100,
                  fit: BoxFit.contain,
                )
                    : const Icon(
                  Icons.directions_car,
                  size: 40,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    v['plateNumber'] ?? '-',
                    style: GoogleFonts.urbanist(
                      textStyle: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'VIN: ${v['vin'] ?? '-'}',
                    style: GoogleFonts.urbanist(
                      textStyle: const TextStyle(
                        color: Color(0xFF57636C),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mileage: ${v['mileage'] ?? '-'} km',
                    style: GoogleFonts.urbanist(
                      textStyle: const TextStyle(
                        color: Color(0xFF57636C),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(v['year'] ?? '')} ${v['brand'] ?? ''} ${v['model'] ?? ''}'
                        .trim(),
                    style: GoogleFonts.urbanist(
                      textStyle: const TextStyle(
                        color: Color(0xFF57636C),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceTile(
    BuildContext context,
    String serviceId,
    Map<String, dynamic> d,
  ) {
    final String title = (d['serviceType'] ?? '-') as String;
    final ts = d['serviceDate'];
    final DateTime? dt = ts is Timestamp ? ts.toDate() : null;
    final String dateStr = dt != null ? _dateFmt.format(dt) : '-';
    final int mileage = (d['mileage'] ?? 0) is int
        ? d['mileage']
        : int.tryParse('${d['mileage']}') ?? 0;
    final double total = (d['grandTotal'] ?? 0) is num
        ? (d['grandTotal'] as num).toDouble()
        : double.tryParse('${d['grandTotal']}') ?? 0.0;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VMServiceRecordWidget(serviceId: serviceId),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFAF6F4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF35252F), width: 1.8),
          boxShadow: const [
            BoxShadow(
              blurRadius: 4,
              color: Color(0x0D000000),
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // left text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.urbanist(
                        textStyle: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateStr,
                      style: GoogleFonts.urbanist(
                        textStyle: const TextStyle(
                          color: Color(0xFF57636C),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.speed,
                          size: 16,
                          color: Color(0xFF4B39EF),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Mileage: $mileage',
                          style: GoogleFonts.urbanist(
                            textStyle: const TextStyle(
                              color: Color(0xFF57636C),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.attach_money,
                          size: 16,
                          color: Color(0xFF04A24C),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _money.format(total),
                          style: GoogleFonts.urbanist(
                            textStyle: const TextStyle(
                              color: Color(0xFF57636C),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF57636C)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackClientSortList(BuildContext context) {
    return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('services')
          .where('vehicleId', isEqualTo: widget.vehicleId)
          .limit(200)
          .get(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final docs = (snap.data?.docs ?? []).toList()
          ..sort((a, b) {
            final da =
                (a.data()['serviceDate'] as Timestamp?)?.toDate() ??
                DateTime(0);
            final db =
                (b.data()['serviceDate'] as Timestamp?)?.toDate() ??
                DateTime(0);
            return db.compareTo(da);
          });
        if (docs.isEmpty) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF021036)),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 8,
                  color: Color(0x1A000000),
                  offset: Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: const Text('No service records found.'),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) =>
              _serviceTile(context, docs[i].id, docs[i].data()),
        );
      },
    );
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
            'Service History',
            style: GoogleFonts.urbanist(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: Color(0xFFfaf6f4),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 2,
        ),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child:
                            FutureBuilder<
                              DocumentSnapshot<Map<String, dynamic>>
                            >(
                              future: _vehicleFuture,
                              builder: (context, snap) {
                                if (snap.connectionState ==
                                    ConnectionState.waiting) {
                                  return Container(
                                    height: 120,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: const Color(0xFF021036),
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          blurRadius: 8,
                                          color: Color(0x1A000000),
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                if (!snap.hasData || !snap.data!.exists) {
                                  return _infoCard(
                                    title: 'Vehicle not found',
                                    subtitleLines: const [
                                      'Please go back and retry.',
                                    ],
                                  );
                                }
                                final v = snap.data!.data()!;
                                return _vehicleCard(v);
                              },
                            ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(20, 16, 0, 16),
                        child: Text(
                          'Service History',
                          style: GoogleFonts.urbanist(
                            textStyle: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  letterSpacing: 0.0,
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: _servicesStream,
                          builder: (context, snap) {
                            if (snap.connectionState ==
                                ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            // If the index is missing or still building, show a fallback (client-side sort).
                            if (snap.hasError) {
                              return _fallbackClientSortList(context);
                            }

                            final docs = snap.data?.docs ?? [];
                            if (docs.isEmpty) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFF021036),
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 8,
                                      color: Color(0x1A000000),
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(20),
                                child: const Text('No service records found.'),
                              );
                            }

                            return ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: docs.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) {
                                final data = docs[i].data();
                                final id = docs[i].id;
                                return _serviceTile(context, id, data);
                              },
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
