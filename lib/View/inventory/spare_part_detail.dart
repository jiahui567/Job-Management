import 'dart:ui';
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
  SparePartController sparePartController = SparePartController();

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }
  //TODO many field is missing, i didnt build correctly the class ba, need to design and think what is really needed and how it work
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
            icon: Icon(
              Icons.arrow_back_rounded,
              color: const Color(0xFFFAF6F4),
              size: 30,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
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
          future: sparePartController.fetchSparePartDetail(widget.sparePartId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data ?? {};

            final partName = data['partName'] ?? '-';
            final partNo = data['partId'] ?? '-';
            final category = data['category'] ?? '-';
            final vendor = data['vendor'] ?? '-';
            final quantity = data['quantity'] ?? -1;
            final minStock = data['minStock'] ?? 0;
            final location = data['department'] ?? '-';
            final unitPrice = data['price']?.toString() ?? '-';
            final lastProcured = data['lastProcured'] ?? '-';
            final nextRestock = data['nextRestock'] ?? '-';
            final usageRate = data['usageRate'] ?? '-';
            final description =
                data['description'] ?? '-';
            final imageUrl =
                data['imageUrl'] ??
                'https://images.unsplash.com/photo-1723155005576-2a3f4670e12c';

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
                      //TODO image, need to save image, load image, now only load network image
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          imageUrl,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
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
                                _infoRow('Part No.:', partNo),
                                _infoRow('Category:', category),
                                _infoRow('Vendor:', vendor),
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
                                  'Location:',
                                  location,
                                  Icons.local_shipping,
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
                                  'Unit Price:',
                                  'RM $unitPrice',
                                  Icons.attach_money,
                                ),
                                _infoRow(
                                  'Last Procured:',
                                  lastProcured,
                                  Icons.receipt,
                                ),
                                _infoRow(
                                  'Next Restock ETA:',
                                  nextRestock,
                                  Icons.schedule,
                                ),
                                _infoRow(
                                  'Usage Rate:',
                                  usageRate,
                                  Icons.trending_up,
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
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.description,
                                  color: Color(0xFF780C28),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    description,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF57636C),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context)=>IVRestockWidget(sparePartId: widget.sparePartId,))
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2CA212),
                              ),
                              child:  Text('Restock', style:
                                GoogleFonts.urbanist(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color:  Colors.white,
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
