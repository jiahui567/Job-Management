import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_flow/Controller/spare_part_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';


class IVLowStockItemWidget extends StatefulWidget {
  const IVLowStockItemWidget({super.key});


  @override
  State<IVLowStockItemWidget> createState() => _IVLowStockItemWidgetState();
}

class _IVLowStockItemWidgetState extends State<IVLowStockItemWidget> {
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor:Color(0xFFEFECEC),
        appBar: AppBar(
          backgroundColor:Color(0xFF021036),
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
            'Low Stock',
            style: GoogleFonts.urbanist(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.normal,
              letterSpacing: 0.0,
              color: Colors.white,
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
                Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFEFECEC),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Color(0xFFFFE6E6),
                            border: Border.all(
                              color: Color(0xFFFF0000),
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Icon(
                                  Icons.warning_rounded,
                                  color: Color(0xFFFF0000),
                                  size: 20,
                                ),
                                SizedBox(width:8),
                                Text(
                                    '3 items below minimum stock level',
                                    style: GoogleFonts.manrope(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      fontStyle: FontStyle.normal,
                                      letterSpacing: 0.0,
                                      color: Color(0xFF57636C),
                                    ),
                                  ),

                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:Color(0xFFB60000),
                                    width: 2,
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Container(
                                            width: 60,
                                            height: 60,
                                            decoration: BoxDecoration(
                                              color: Color(0xFFFFF0F0),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            child: Align(
                                              alignment:
                                              AlignmentDirectional(0, 0),
                                              child: Icon(
                                                Icons.settings_rounded,
                                                color: Color(0xFFE74852),
                                                size: 32,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width:12),
                                          Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Engine Oil Filter',
                                                  style: GoogleFonts.urbanist(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF101213),
                                                  ),
                                                ),
                                                Text(
                                                  'Part ID: OIL-021 • Category: Engine',
                                                  style: GoogleFonts.urbanist(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF57636C),
                                                  ),
                                                ),
                                                Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(0, 4, 0, 0),
                                                  child: Row(
                                                    mainAxisSize:
                                                    MainAxisSize.max,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                            8, 4, 8, 4),
                                                        child: Container(
                                                          decoration:
                                                          BoxDecoration(
                                                            color:Color(0xFFCB3E49),
                                                            borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                4),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                            EdgeInsets.all(
                                                                8),
                                                            child: Text(
                                                              '3 units',
                                                              style:GoogleFonts.manrope(
                                                                fontSize: 11,
                                                                fontWeight: FontWeight.w600,
                                                                fontStyle: FontStyle.normal,
                                                                letterSpacing: 0.0,
                                                                color: Color(0xFFF1F4F8),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width:8),
                                                      Text(
                                                        'Min: 10 units',
                                                        style:GoogleFonts.urbanist(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w600,
                                                          fontStyle: FontStyle.normal,
                                                          letterSpacing: 0.0,
                                                          color: Color(0xFF57636C),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),

                                        ],
                                      ),
                                      const SizedBox(height:12),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Supplier: AutoSupplies Co.',
                                                  style: GoogleFonts.urbanist(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF57636C),
                                                  ),
                                                ),
                                                Text(
                                                  'Last Restocked: 1 Jul 2025',
                                                  style: GoogleFonts.urbanist(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF57636C),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width:8),
                                          Column(
                                            mainAxisSize: MainAxisSize.max,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                'Critical',
                                                style:GoogleFonts.urbanist(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  fontStyle: FontStyle.normal,
                                                  letterSpacing: 0.0,
                                                  color: Color(0xFFE74852),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      SizedBox(height:12),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: SizedBox(
                                              height: 32,
                                              child: ElevatedButton(
                                                onPressed: () {
                                                  print('Button pressed ...');
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                                  backgroundColor: const Color(0xFFCB3E49),
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                ),
                                                child: Text(
                                                  'Request Restock',
                                                  style: GoogleFonts.notoSans(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    fontStyle: FontStyle.normal,
                                                    color: const Color(0xFFF1F4F8),
                                                  ),
                                                ),
                                              ),
                                            )
                                          ),
                                          const SizedBox(width:8),
                                          Expanded(
                                            child:SizedBox(
                                              height: 32,
                                              child: OutlinedButton(
                                                onPressed: () {
                                                  print('Button pressed ...');
                                                },
                                                style: OutlinedButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                                  backgroundColor: const Color(0xFFF1F4F8),
                                                  elevation: 0,
                                                  side: const BorderSide(
                                                    color: Color(0xFF233D4A),
                                                    width: 1,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                ),
                                                child: Text(
                                                  'Details',
                                                  style: GoogleFonts.notoSans(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    fontStyle: FontStyle.normal,
                                                    color: const Color(0xFF233D4A),
                                                  ),
                                                ),
                                              ),
                                            )
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height:12),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height:20),
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Color(0xFFFF8500),
                                    width: 2,
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Container(
                                            width: 60,
                                            height: 60,
                                            decoration: BoxDecoration(
                                              color: Color(0xFFFFF8F0),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            child: Align(
                                              alignment:
                                              AlignmentDirectional(0, 0),
                                              child: Icon(
                                                Icons.build_rounded,
                                                color: Color(0xFFFF8C00),
                                                size: 32,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width:12),
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Air Filter',
                                                  style:GoogleFonts.urbanist(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF101213),
                                                  ),
                                                ),
                                                Text(
                                                  'Part ID: AIR-055 • Category: Engine',
                                                  style:GoogleFonts.urbanist(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF57636C),
                                                  ),
                                                ),
                                                Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(0, 4, 0, 0),
                                                  child: Row(
                                                    mainAxisSize:
                                                    MainAxisSize.max,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(
                                                            8, 4, 8, 4),
                                                        child: Container(
                                                          decoration:
                                                          BoxDecoration(
                                                            color: Color(
                                                                0xFFFF8C00),
                                                            borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                4),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                            EdgeInsets.all(
                                                                8),
                                                            child: Text(
                                                              '7 units',
                                                              style: GoogleFonts.manrope(
                                                                fontSize: 11,
                                                                fontWeight: FontWeight.w600,
                                                                fontStyle: FontStyle.normal,
                                                                letterSpacing: 0.0,
                                                                color: Color(0xFFF1F4F8),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width:8),
                                                      Text(
                                                        'Min: 15 units',
                                                        style:
                                                        GoogleFonts.manrope(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w600,
                                                          fontStyle: FontStyle.normal,
                                                          letterSpacing: 0.0,
                                                          color: Color(0xFF57636C),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height:12),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Supplier: CarParts Ltd',
                                                  style: GoogleFonts.manrope(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF57636C),
                                                  ),
                                                ),
                                                Text(
                                                  'Last Restocked: 15 Jun 2025',
                                                  style: GoogleFonts.manrope(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF57636C),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width:8),
                                          Column(
                                            mainAxisSize: MainAxisSize.max,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                'Low',
                                                style:GoogleFonts.manrope(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  fontStyle: FontStyle.normal,
                                                  letterSpacing: 0.0,
                                                  color: Color(0xFFF8C000),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height:12),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child:SizedBox(
                                              height: 32,
                                              child: ElevatedButton(
                                                onPressed: () {
                                                  print('Button pressed ...');
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                                  backgroundColor: const Color(0xFFF28309),
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    side: const BorderSide(
                                                      color: Colors.transparent,
                                                      width: 1,
                                                    ),
                                                  ),
                                                ),
                                                child: Text(
                                                  'Request Restock',
                                                  style: GoogleFonts.notoSans(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    fontStyle: FontStyle.normal,
                                                    color: const Color(0xFFF1F4F8),
                                                  ),
                                                ),
                                              ),
                                            )
                                          ),
                                          const SizedBox(width:8),
                                          Expanded(
                                            child:SizedBox(
                                              height: 32,
                                              child: OutlinedButton(
                                                onPressed: () {
                                                  print('Button pressed ...');
                                                },
                                                style: OutlinedButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                                  backgroundColor: const Color(0xFFF1F4F8),
                                                  elevation: 0,
                                                  side: const BorderSide(
                                                    color: Color(0xFF233D4A),
                                                    width: 1,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                ),
                                                child: Text(
                                                  'Details',
                                                  style: GoogleFonts.notoSans(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    fontStyle: FontStyle.normal,
                                                    color: const Color(0xFF233D4A),
                                                  ),
                                                ),
                                              ),
                                            )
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
