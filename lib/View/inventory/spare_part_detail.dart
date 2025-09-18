import 'dart:convert';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flow/View/inventory/restock.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../Controller/spare_part_controller.dart';

class IVSparePartDetailsWidget extends StatefulWidget {
  final String sparePartId;
  const IVSparePartDetailsWidget({super.key, required this.sparePartId});

  @override
  State<IVSparePartDetailsWidget> createState() =>
      _IVSparePartDetailsWidgetState();
}

class _IVSparePartDetailsWidgetState extends State<IVSparePartDetailsWidget> {
  final SparePartController sparePartController = SparePartController();

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  late Future<Map<String, dynamic>?> _detailFuture;
  bool _hasUpdates = false;

  @override
  void initState() {
    super.initState();
    _detailFuture =
        sparePartController.fetchSparePartDetail(widget.sparePartId);
  }

  void _refreshDetail() {
    setState(() {
      _detailFuture =
          sparePartController.fetchSparePartDetail(widget.sparePartId);
    });
  }

  void _popWithResult() {
    Navigator.pop(context, _hasUpdates);
  }

  Future<bool> _onWillPop() async {
    _popWithResult();
    return false;
  }

  //TODO many field is missing, i didnt build correctly the class ba, need to design and think what is really needed and how it work
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: GestureDetector(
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
              icon: Icon(
                Icons.arrow_back_rounded,
                color: const Color(0xFFFAF6F4),
                size: 30,
              ),
              onPressed: _popWithResult,
              iconSize: 60,
              padding: EdgeInsets.zero,
            ),
            title: Text(
              'Details',
              style: GoogleFonts.urbanist(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.normal,
                letterSpacing: 0.0,
                color: Color(0xFFF1F4F8),
              ),
            ),
            actions: [],
            centerTitle: false,
            elevation: 0,
          ),
          body: FutureBuilder<Map<String, dynamic>?>(
            future: _detailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data ?? {};

            final partName = data['partName'] ?? '-';
            final partNo = data['partId'] ?? '-';
            final category = data['category'] ?? '-';
            final quantity = data['quantity'] ?? -1;
            final minStock = data['minStock'] ?? 0;
            final unitPrice = data['sellPrice']?.toString() ?? '-';
            final costPrice = data['cost']?.toString() ?? '-';

            DateTime? asDate(dynamic v) {
              if (v == null) return null;
              if (v is Timestamp) return v.toDate();
              if (v is DateTime) return v;
              if (v is int) {
                return DateTime.fromMillisecondsSinceEpoch(
                  v,
                );
              }
              if (v is String) return DateTime.tryParse(v);
              return null;
            }

            // Use 'requestedDate' or whatever your field is named
            final DateTime? lastProcuredDt = asDate(data['requestedDate']);

            // If you have intl in pubspec, format nicely; otherwise use a basic fallback
            String _formatDate(DateTime? dt) {
              if (dt == null) return '-';
              // If you have intl: import 'package:intl/intl.dart';
              // return DateFormat('dd MMM yyyy, h:mm a').format(dt);
              return '${dt.year.toString().padLeft(4, '0')}-'
                  '${dt.month.toString().padLeft(2, '0')}-'
                  '${dt.day.toString().padLeft(2, '0')} '
                  '${dt.hour.toString().padLeft(2, '0')}:'
                  '${dt.minute.toString().padLeft(2, '0')}';
            }

            final lastProcured = _formatDate(lastProcuredDt);

            final description = data['description'] ?? '-';
            final imageBase64 =
                data['imagePath'] ??
                '';

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: imageBase64.isNotEmpty
                            ? Image.memory(
                          base64Decode(imageBase64),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.contain,
                        )
                            : Container(
                          color: const Color(0xFFF1F4F8),
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 60,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // NAME
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        0,
                        16,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partName,
                            style: GoogleFonts.urbanist(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF101518),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // BASIC INFO
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                // _infoRow('Part No.:', partNo),
                                _infoRow('Category:', category),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _infoRow(
                                  'Current Stock:',
                                  '$quantity units',
                                  Icons.inventory_2,
                                ),
                                _infoRow(
                                  'Min Stock Level:',
                                  '$minStock units',
                                  Icons.store,
                                ),
                                _infoRow(
                                  'Status:',
                                  quantity == 0
                                      ? 'Out of Stock ❌'
                                      : (quantity < minStock
                                            ? 'Low Stock ⚠️'
                                            : 'In Stock ✅'),
                                  Icons.warning,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // PRICE & OTHERS
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _infoRow(
                                  'Cost Price:',
                                  'RM $costPrice',
                                  Icons.attach_money,
                                ),
                                _infoRow(
                                  'Unit Price:',
                                  'RM $unitPrice',
                                  Icons.attach_money,
                                ),
                                _infoRow(
                                  'Last Procured:',
                                  lastProcured,
                                  Icons.receipt,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // DESCRIPTION
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.description,
                                      color: Color(0xFF780C28),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Description",
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF101518),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                Text(
                                  description,
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF57636C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: ElevatedButton(
                              onPressed: () async {
                                final didRestock = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => IVRestockWidget(
                                      sparePartId: widget.sparePartId,
                                    ),
                                  ),
                                );
                                if (didRestock == true) {
                                  _hasUpdates = true;
                                  _refreshDetail();
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2CA212),
                              ),
                              child: Text(
                                'Restock',
                                style: GoogleFonts.urbanist(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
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
          },
        ),
      ),
    );
  }
}

Widget _infoRow(String label, String value, [IconData? icon]) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: Colors.grey),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF101518),
              ),
            ),
          ],
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF101518),
          ),
        ),
      ],
    ),
  );
}
