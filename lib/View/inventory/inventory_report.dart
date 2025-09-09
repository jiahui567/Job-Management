import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';


class IVInventoryReportWidget extends StatefulWidget {
  const IVInventoryReportWidget({super.key});

  static String routeName = 'IV_InventoryReport';
  static String routePath = 'iVInventoryReport';

  @override
  State<IVInventoryReportWidget> createState() =>
      _IVInventoryReportWidgetState();
}

class _IVInventoryReportWidgetState extends State<IVInventoryReportWidget> {

  final List<String> _options = const [
    'All Parts',
    'Brake Pad A1',
    'Filter Oil',
    'Engine Belt',
  ];
  final List<String> _optionWarehouose = const [
    'All Locations',
    'Warehouse A',
    'Warehouse B',
    'Service Bay 1',
  ];
  final List<String> _optionStock = const [
    'Stock Level',
    'Restock Log',
    'Usage Report',
  ];

  String? _selected,_selectedWarehouse,_selectedStock;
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
        backgroundColor: Color(0xFFF1F4F8),
        appBar: AppBar(
          backgroundColor: Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            iconSize: 60,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFFfaf6f4),
              size: 30,
            ),
            onPressed: () async {
              Navigator.pop(context);
            },
          ),
          title: Text(
            'Inventory Report',
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w800,
              color: const Color(0xFFF1F4F8),
              fontSize: 20,
            ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 2,
        ),
        body: SafeArea(
          top: true,
          child: Container(
            decoration: BoxDecoration(
              color: Color(0xFFEFECEC),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height:12),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Color(0xFFE0E3E7),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            SizedBox(height:16),
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Filter Options',
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF3B2E5A),
                                    fontSize: 18,
                                  ),
                                ),
                                Icon(
                                  Icons.expand_more_rounded,
                                  color: Color(0xFF57636C),
                                  size: 20,
                                ),
                              ],
                            ),
                            SizedBox(height:12),
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        width: MediaQuery.sizeOf(context).width *
                                            0.45,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFF1F4F8),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Color(0xFFE0E3E7),
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsetsDirectional.fromSTEB(
                                              12, 12, 12, 12),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Start Date',
                                                style: GoogleFonts.urbanist(
                                                  fontWeight: FontWeight.w800,
                                                  color: const Color(0xFF3B2E5A),
                                                  fontSize: 14,
                                                ),
                                              ),
                                              Icon(
                                                Icons.calendar_today_rounded,
                                                color:Color(0xFF021036),
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width:8),
                                    Expanded(
                                      child: Container(
                                        width: MediaQuery.sizeOf(context).width *
                                            0.45,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFF1F4F8),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Color(0xFFE0E3E7),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsetsDirectional.fromSTEB(
                                              12, 12, 12, 12),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'End Date',
                                                style: GoogleFonts.urbanist(
                                                  fontWeight: FontWeight.w800,
                                                  color: const Color(0xFF3B2E5A),
                                                  fontSize: 14,
                                                ),
                                              ),
                                              Icon(
                                                Icons.calendar_today_rounded,
                                                color:Color(0xFF021036),
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:12),

                                DropdownButtonFormField<String>(
                                    value: _selected,
                                    items: _options
                                        .map((o) => DropdownMenuItem<String>(
                                      value: o,
                                      child: Text(
                                        o,
                                        style: GoogleFonts.urbanist(
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF3B2E5A),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ))
                                        .toList(),
                                    onChanged: (val) => setState(() => _selected = val), // safeSetState
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Color(0xFF57636C),
                                      size: 20,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Select Spare Part',
                                      hintStyle: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                        fontSize: 14,
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFFF1F4F8),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFE0E3E7), // borderColor
                                          width: 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFE0E3E7),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    style: GoogleFonts.urbanist(
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF3B2E5A),
                                      fontSize: 14,
                                    ),
                                    dropdownColor: const Color(0xFFF1F4F8),
                                  ),

                                SizedBox(height:12),

                                DropdownButtonFormField<String>(
                                  value: _selectedWarehouse,
                                  items: _optionWarehouose
                                      .map((option) => DropdownMenuItem<String>(
                                    value: option,
                                    child: Text(
                                      option,
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF3B2E5A),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ))
                                      .toList(),
                                  onChanged: (val) => setState(() => _selectedWarehouse = val), // safeSetState
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xFF57636C),
                                    size: 20,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Select Location',
                                    hintStyle: GoogleFonts.urbanist(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                      fontSize: 14,
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF1F4F8),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE0E3E7), // borderColor
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE0E3E7),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF3B2E5A),
                                    fontSize: 14,
                                  ),
                                  dropdownColor: const Color(0xFFF1F4F8),
                                ),
                                SizedBox(height:12),
                                DropdownButtonFormField<String>(
                                  value: _selectedStock,
                                  items: _optionStock
                                      .map((option) => DropdownMenuItem<String>(
                                    value: option,
                                    child: Text(
                                      option,
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF3B2E5A),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ))
                                      .toList(),
                                  onChanged: (val) => setState(() => _selectedStock = val),
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xFF57636C),
                                    size: 20,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Report Type',
                                    hintStyle: GoogleFonts.urbanist(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                      fontSize: 14,
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF1F4F8),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE0E3E7),
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE0E3E7),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF3B2E5A),
                                    fontSize: 14,
                                  ),
                                  dropdownColor: const Color(0xFFF1F4F8),
                                ),
                              ]
                            ),
                            SizedBox(height:12),

                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child:ElevatedButton.icon(
                                    onPressed: () {
                                      print('Button pressed ...');
                                    },
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    label: Text(
                                      'Apply Filter',
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        fontSize: 18,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(double.infinity, 44),
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      backgroundColor: const Color(0xFF233D4A),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width:12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      print('Button pressed ...');
                                    },
                                    icon: const Icon(
                                      Icons.download_rounded,
                                      size: 18,
                                      color: Color(0xFF08415A),
                                    ),
                                    label: Text(
                                      'Export CSV',
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF233D4A),
                                        fontSize: 18,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(double.infinity, 44),
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      backgroundColor: const Color(0xFFF1F4F8),
                                      side: const BorderSide(
                                        color: Color(0xFF233D4A),
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height:16),
                          ]
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height:12),
                  Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color:Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Color(0xFF233D4A),
                            width:1.5
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              SizedBox(height:12),
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Report Results',
                                    style: GoogleFonts.urbanist(
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF3B2E5A),
                                      fontSize: 18,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        8, 4, 8, 4),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Color(0xFFB60000),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(8),
                                        child: Text(
                                          '24 items',
                                          style: GoogleFonts.urbanist(
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFFFAF6F4),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: double.infinity,
                                height: 1,
                                decoration: BoxDecoration(
                                  color:Color(0xFF021036),
                                ),
                              ),
                              Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceAround,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Spare Part',
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF57636C),
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      'Qty',
                                      textAlign: TextAlign.center,
                                      style:GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF57636C),
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      'Location',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF57636C),
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      'Date',
                                      textAlign: TextAlign.end,
                                      style:GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF57636C),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),

                              // ListView(
                              //   padding: EdgeInsets.zero,
                              //   primary: false,
                              //   shrinkWrap: true,
                              //   scrollDirection: Axis.vertical,
                              //   children: [
                              //     Column(
                              //       mainAxisSize: MainAxisSize.max,
                              //       children: [
                              //         Padding(
                              //           padding: EdgeInsetsDirectional.fromSTEB(
                              //               0, 12, 0, 12),
                              //           child: Container(
                              //             width: double.infinity,
                              //             decoration: BoxDecoration(
                              //               color: FlutterFlowTheme.of(context)
                              //                   .primaryBackground,
                              //               borderRadius:
                              //               BorderRadius.circular(8),
                              //             ),
                              //             child: Padding(
                              //               padding: EdgeInsets.all(12),
                              //               child: Row(
                              //                 mainAxisSize: MainAxisSize.max,
                              //                 mainAxisAlignment:
                              //                 MainAxisAlignment
                              //                     .spaceBetween,
                              //                 crossAxisAlignment:
                              //                 CrossAxisAlignment.center,
                              //                 children: [
                              //                   Column(
                              //                     mainAxisSize:
                              //                     MainAxisSize.max,
                              //                     crossAxisAlignment:
                              //                     CrossAxisAlignment.start,
                              //                     children: [
                              //                       Text(
                              //                         'Brake Pad A1',
                              //                         style: FlutterFlowTheme
                              //                             .of(context)
                              //                             .bodyMedium
                              //                             .override(
                              //                           fontFamily:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodyMediumFamily,
                              //                           fontSize: 14,
                              //                           letterSpacing: 0.0,
                              //                           fontWeight:
                              //                           FontWeight.w600,
                              //                           useGoogleFonts:
                              //                           !FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodyMediumIsCustom,
                              //                         ),
                              //                       ),
                              //                       Padding(
                              //                         padding:
                              //                         EdgeInsetsDirectional
                              //                             .fromSTEB(
                              //                             0, 2, 0, 0),
                              //                         child: Text(
                              //                           'Part #BP-001',
                              //                           style:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodySmall
                              //                               .override(
                              //                             fontFamily: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallFamily,
                              //                             color: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .secondaryText,
                              //                             fontSize: 12,
                              //                             letterSpacing:
                              //                             0.0,
                              //                             useGoogleFonts:
                              //                             !FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallIsCustom,
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ],
                              //                   ),
                              //                   Padding(
                              //                     padding: EdgeInsetsDirectional
                              //                         .fromSTEB(0, 4, 8, 4),
                              //                     child: Container(
                              //                       width: 50,
                              //                       decoration: BoxDecoration(
                              //                         color:
                              //                         FlutterFlowTheme.of(
                              //                             context)
                              //                             .success,
                              //                         borderRadius:
                              //                         BorderRadius.circular(
                              //                             6),
                              //                       ),
                              //                       child: Padding(
                              //                         padding:
                              //                         EdgeInsets.all(8),
                              //                         child: Text(
                              //                           '20',
                              //                           textAlign:
                              //                           TextAlign.center,
                              //                           style:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodySmall
                              //                               .override(
                              //                             fontFamily: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallFamily,
                              //                             color: Colors
                              //                                 .white,
                              //                             fontSize: 12,
                              //                             letterSpacing:
                              //                             0.0,
                              //                             fontWeight:
                              //                             FontWeight
                              //                                 .w600,
                              //                             useGoogleFonts:
                              //                             !FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallIsCustom,
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ),
                              //                   ),
                              //                   Text(
                              //                     'Warehouse A',
                              //                     textAlign: TextAlign.center,
                              //                     style:
                              //                     FlutterFlowTheme.of(
                              //                         context)
                              //                         .bodyMedium
                              //                         .override(
                              //                       fontFamily:
                              //                       FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumFamily,
                              //                       fontSize: 12,
                              //                       letterSpacing: 0.0,
                              //                       useGoogleFonts:
                              //                       !FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumIsCustom,
                              //                     ),
                              //                   ),
                              //                   Text(
                              //                     '29/07',
                              //                     textAlign: TextAlign.end,
                              //                     style:
                              //                     FlutterFlowTheme.of(
                              //                         context)
                              //                         .bodyMedium
                              //                         .override(
                              //                       fontFamily:
                              //                       FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumFamily,
                              //                       fontSize: 12,
                              //                       letterSpacing: 0.0,
                              //                       useGoogleFonts:
                              //                       !FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumIsCustom,
                              //                     ),
                              //                   ),
                              //                 ],
                              //               ),
                              //             ),
                              //           ),
                              //         ),
                              //         Padding(
                              //           padding: EdgeInsetsDirectional.fromSTEB(
                              //               0, 8, 0, 8),
                              //           child: Container(
                              //             width: double.infinity,
                              //             height: 1,
                              //             decoration: BoxDecoration(
                              //               color: FlutterFlowTheme.of(context)
                              //                   .alternate,
                              //             ),
                              //           ),
                              //         ),
                              //         Padding(
                              //           padding: EdgeInsetsDirectional.fromSTEB(
                              //               0, 12, 0, 12),
                              //           child: Container(
                              //             width: double.infinity,
                              //             decoration: BoxDecoration(
                              //               color: FlutterFlowTheme.of(context)
                              //                   .primaryBackground,
                              //               borderRadius:
                              //               BorderRadius.circular(8),
                              //             ),
                              //             child: Padding(
                              //               padding: EdgeInsets.all(12),
                              //               child: Row(
                              //                 mainAxisSize: MainAxisSize.max,
                              //                 mainAxisAlignment:
                              //                 MainAxisAlignment
                              //                     .spaceBetween,
                              //                 crossAxisAlignment:
                              //                 CrossAxisAlignment.center,
                              //                 children: [
                              //                   Column(
                              //                     mainAxisSize:
                              //                     MainAxisSize.max,
                              //                     crossAxisAlignment:
                              //                     CrossAxisAlignment.start,
                              //                     children: [
                              //                       Text(
                              //                         'Filter Oil',
                              //                         style: FlutterFlowTheme
                              //                             .of(context)
                              //                             .bodyMedium
                              //                             .override(
                              //                           fontFamily:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodyMediumFamily,
                              //                           fontSize: 14,
                              //                           letterSpacing: 0.0,
                              //                           fontWeight:
                              //                           FontWeight.w600,
                              //                           useGoogleFonts:
                              //                           !FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodyMediumIsCustom,
                              //                         ),
                              //                       ),
                              //                       Padding(
                              //                         padding:
                              //                         EdgeInsetsDirectional
                              //                             .fromSTEB(
                              //                             0, 2, 0, 0),
                              //                         child: Text(
                              //                           'Part #FO-002',
                              //                           style:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodySmall
                              //                               .override(
                              //                             fontFamily: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallFamily,
                              //                             color: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .secondaryText,
                              //                             fontSize: 12,
                              //                             letterSpacing:
                              //                             0.0,
                              //                             useGoogleFonts:
                              //                             !FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallIsCustom,
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ],
                              //                   ),
                              //                   Padding(
                              //                     padding: EdgeInsetsDirectional
                              //                         .fromSTEB(8, 4, 8, 4),
                              //                     child: Container(
                              //                       width: 50,
                              //                       decoration: BoxDecoration(
                              //                         color:
                              //                         FlutterFlowTheme.of(
                              //                             context)
                              //                             .error,
                              //                         borderRadius:
                              //                         BorderRadius.circular(
                              //                             6),
                              //                       ),
                              //                       child: Padding(
                              //                         padding:
                              //                         EdgeInsets.all(8),
                              //                         child: Text(
                              //                           '0',
                              //                           textAlign:
                              //                           TextAlign.center,
                              //                           style:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodySmall
                              //                               .override(
                              //                             fontFamily: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallFamily,
                              //                             color: Colors
                              //                                 .white,
                              //                             fontSize: 12,
                              //                             letterSpacing:
                              //                             0.0,
                              //                             fontWeight:
                              //                             FontWeight
                              //                                 .w600,
                              //                             useGoogleFonts:
                              //                             !FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallIsCustom,
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ),
                              //                   ),
                              //                   Text(
                              //                     'Warehouse B',
                              //                     textAlign: TextAlign.center,
                              //                     style:
                              //                     FlutterFlowTheme.of(
                              //                         context)
                              //                         .bodyMedium
                              //                         .override(
                              //                       fontFamily:
                              //                       FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumFamily,
                              //                       fontSize: 12,
                              //                       letterSpacing: 0.0,
                              //                       useGoogleFonts:
                              //                       !FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumIsCustom,
                              //                     ),
                              //                   ),
                              //                   Text(
                              //                     '28/07',
                              //                     textAlign: TextAlign.end,
                              //                     style:
                              //                     FlutterFlowTheme.of(
                              //                         context)
                              //                         .bodyMedium
                              //                         .override(
                              //                       fontFamily:
                              //                       FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumFamily,
                              //                       fontSize: 12,
                              //                       letterSpacing: 0.0,
                              //                       useGoogleFonts:
                              //                       !FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumIsCustom,
                              //                     ),
                              //                   ),
                              //                 ],
                              //               ),
                              //             ),
                              //           ),
                              //         ),
                              //         Padding(
                              //           padding: EdgeInsetsDirectional.fromSTEB(
                              //               0, 8, 0, 8),
                              //           child: Container(
                              //             width: double.infinity,
                              //             height: 1,
                              //             decoration: BoxDecoration(
                              //               color: FlutterFlowTheme.of(context)
                              //                   .alternate,
                              //             ),
                              //           ),
                              //         ),
                              //         Padding(
                              //           padding: EdgeInsetsDirectional.fromSTEB(
                              //               0, 12, 0, 12),
                              //           child: Container(
                              //             width: double.infinity,
                              //             decoration: BoxDecoration(
                              //               color: FlutterFlowTheme.of(context)
                              //                   .primaryBackground,
                              //               borderRadius:
                              //               BorderRadius.circular(8),
                              //             ),
                              //             child: Padding(
                              //               padding: EdgeInsets.all(12),
                              //               child: Row(
                              //                 mainAxisSize: MainAxisSize.max,
                              //                 mainAxisAlignment:
                              //                 MainAxisAlignment
                              //                     .spaceBetween,
                              //                 crossAxisAlignment:
                              //                 CrossAxisAlignment.center,
                              //                 children: [
                              //                   Column(
                              //                     mainAxisSize:
                              //                     MainAxisSize.max,
                              //                     crossAxisAlignment:
                              //                     CrossAxisAlignment.start,
                              //                     children: [
                              //                       Text(
                              //                         'Engine Belt',
                              //                         style: FlutterFlowTheme
                              //                             .of(context)
                              //                             .bodyMedium
                              //                             .override(
                              //                           fontFamily:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodyMediumFamily,
                              //                           fontSize: 14,
                              //                           letterSpacing: 0.0,
                              //                           fontWeight:
                              //                           FontWeight.w600,
                              //                           useGoogleFonts:
                              //                           !FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodyMediumIsCustom,
                              //                         ),
                              //                       ),
                              //                       Padding(
                              //                         padding:
                              //                         EdgeInsetsDirectional
                              //                             .fromSTEB(
                              //                             0, 2, 0, 0),
                              //                         child: Text(
                              //                           'Part #EB-003',
                              //                           style:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodySmall
                              //                               .override(
                              //                             fontFamily: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallFamily,
                              //                             color: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .secondaryText,
                              //                             fontSize: 12,
                              //                             letterSpacing:
                              //                             0.0,
                              //                             useGoogleFonts:
                              //                             !FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallIsCustom,
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ],
                              //                   ),
                              //                   Padding(
                              //                     padding: EdgeInsetsDirectional
                              //                         .fromSTEB(8, 4, 8, 4),
                              //                     child: Container(
                              //                       width: 50,
                              //                       decoration: BoxDecoration(
                              //                         color: Colors.orange,
                              //                         borderRadius:
                              //                         BorderRadius.circular(
                              //                             6),
                              //                       ),
                              //                       child: Padding(
                              //                         padding:
                              //                         EdgeInsets.all(8),
                              //                         child: Text(
                              //                           '5',
                              //                           textAlign:
                              //                           TextAlign.center,
                              //                           style:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodySmall
                              //                               .override(
                              //                             fontFamily: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallFamily,
                              //                             color: Colors
                              //                                 .white,
                              //                             fontSize: 12,
                              //                             letterSpacing:
                              //                             0.0,
                              //                             fontWeight:
                              //                             FontWeight
                              //                                 .w600,
                              //                             useGoogleFonts:
                              //                             !FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallIsCustom,
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ),
                              //                   ),
                              //                   Text(
                              //                     'Service Bay 1',
                              //                     textAlign: TextAlign.center,
                              //                     style:
                              //                     FlutterFlowTheme.of(
                              //                         context)
                              //                         .bodyMedium
                              //                         .override(
                              //                       fontFamily:
                              //                       FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumFamily,
                              //                       fontSize: 12,
                              //                       letterSpacing: 0.0,
                              //                       useGoogleFonts:
                              //                       !FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumIsCustom,
                              //                     ),
                              //                   ),
                              //                   Text(
                              //                     '27/07',
                              //                     textAlign: TextAlign.end,
                              //                     style:
                              //                     FlutterFlowTheme.of(
                              //                         context)
                              //                         .bodyMedium
                              //                         .override(
                              //                       fontFamily:
                              //                       FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumFamily,
                              //                       fontSize: 12,
                              //                       letterSpacing: 0.0,
                              //                       useGoogleFonts:
                              //                       !FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumIsCustom,
                              //                     ),
                              //                   ),
                              //                 ],
                              //               ),
                              //             ),
                              //           ),
                              //         ),
                              //         Padding(
                              //           padding: EdgeInsetsDirectional.fromSTEB(
                              //               0, 8, 0, 8),
                              //           child: Container(
                              //             width: double.infinity,
                              //             height: 1,
                              //             decoration: BoxDecoration(
                              //               color: FlutterFlowTheme.of(context)
                              //                   .alternate,
                              //             ),
                              //           ),
                              //         ),
                              //         Padding(
                              //           padding: EdgeInsetsDirectional.fromSTEB(
                              //               0, 12, 0, 12),
                              //           child: Container(
                              //             width: double.infinity,
                              //             decoration: BoxDecoration(
                              //               color: FlutterFlowTheme.of(context)
                              //                   .primaryBackground,
                              //               borderRadius:
                              //               BorderRadius.circular(8),
                              //             ),
                              //             child: Padding(
                              //               padding: EdgeInsets.all(12),
                              //               child: Row(
                              //                 mainAxisSize: MainAxisSize.max,
                              //                 mainAxisAlignment:
                              //                 MainAxisAlignment
                              //                     .spaceBetween,
                              //                 crossAxisAlignment:
                              //                 CrossAxisAlignment.center,
                              //                 children: [
                              //                   Column(
                              //                     mainAxisSize:
                              //                     MainAxisSize.max,
                              //                     crossAxisAlignment:
                              //                     CrossAxisAlignment.start,
                              //                     children: [
                              //                       Text(
                              //                         'Spark Plugs',
                              //                         style: FlutterFlowTheme
                              //                             .of(context)
                              //                             .bodyMedium
                              //                             .override(
                              //                           fontFamily:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodyMediumFamily,
                              //                           fontSize: 14,
                              //                           letterSpacing: 0.0,
                              //                           fontWeight:
                              //                           FontWeight.w600,
                              //                           useGoogleFonts:
                              //                           !FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodyMediumIsCustom,
                              //                         ),
                              //                       ),
                              //                       Padding(
                              //                         padding:
                              //                         EdgeInsetsDirectional
                              //                             .fromSTEB(
                              //                             0, 2, 0, 0),
                              //                         child: Text(
                              //                           'Part #SP-004',
                              //                           style:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodySmall
                              //                               .override(
                              //                             fontFamily: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallFamily,
                              //                             color: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .secondaryText,
                              //                             fontSize: 12,
                              //                             letterSpacing:
                              //                             0.0,
                              //                             useGoogleFonts:
                              //                             !FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallIsCustom,
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ],
                              //                   ),
                              //                   Padding(
                              //                     padding: EdgeInsetsDirectional
                              //                         .fromSTEB(8, 4, 8, 4),
                              //                     child: Container(
                              //                       width: 50,
                              //                       decoration: BoxDecoration(
                              //                         color:
                              //                         FlutterFlowTheme.of(
                              //                             context)
                              //                             .success,
                              //                         borderRadius:
                              //                         BorderRadius.circular(
                              //                             6),
                              //                       ),
                              //                       child: Padding(
                              //                         padding:
                              //                         EdgeInsets.all(8),
                              //                         child: Text(
                              //                           '15',
                              //                           textAlign:
                              //                           TextAlign.center,
                              //                           style:
                              //                           FlutterFlowTheme.of(
                              //                               context)
                              //                               .bodySmall
                              //                               .override(
                              //                             fontFamily: FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallFamily,
                              //                             color: Colors
                              //                                 .white,
                              //                             fontSize: 12,
                              //                             letterSpacing:
                              //                             0.0,
                              //                             fontWeight:
                              //                             FontWeight
                              //                                 .w600,
                              //                             useGoogleFonts:
                              //                             !FlutterFlowTheme.of(
                              //                                 context)
                              //                                 .bodySmallIsCustom,
                              //                           ),
                              //                         ),
                              //                       ),
                              //                     ),
                              //                   ),
                              //                   Text(
                              //                     'Warehouse A',
                              //                     textAlign: TextAlign.center,
                              //                     style:
                              //                     FlutterFlowTheme.of(
                              //                         context)
                              //                         .bodyMedium
                              //                         .override(
                              //                       fontFamily:
                              //                       FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumFamily,
                              //                       fontSize: 12,
                              //                       letterSpacing: 0.0,
                              //                       useGoogleFonts:
                              //                       !FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumIsCustom,
                              //                     ),
                              //                   ),
                              //                   Text(
                              //                     '26/07',
                              //                     textAlign: TextAlign.end,
                              //                     style:
                              //                     FlutterFlowTheme.of(
                              //                         context)
                              //                         .bodyMedium
                              //                         .override(
                              //                       fontFamily:
                              //                       FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumFamily,
                              //                       fontSize: 12,
                              //                       letterSpacing: 0.0,
                              //                       useGoogleFonts:
                              //                       !FlutterFlowTheme.of(
                              //                           context)
                              //                           .bodyMediumIsCustom,
                              //                     ),
                              //                   ),
                              //                 ],
                              //               ),
                              //             ),
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //   ],
                              // ),
                              SizedBox(height:12),
                            ],
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: 16),
                ]
              ),
            ),
          ),
        ),
      ),
    );
  }
}
