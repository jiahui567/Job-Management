import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';



class IVSparePartDetailsWidget extends StatefulWidget {
  const IVSparePartDetailsWidget({super.key});

  static String routeName = 'IV_SparePartDetails';
  static String routePath = 'iVSparePartDetails';

  @override
  State<IVSparePartDetailsWidget> createState() =>
      _IVSparePartDetailsWidgetState();
}

class _IVSparePartDetailsWidgetState extends State<IVSparePartDetailsWidget> {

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
        body: SafeArea(
          top: true,
          child: Padding(
            padding: EdgeInsets.all(10),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                      child: Image.network(
                        'https://images.unsplash.com/photo-1723155005576-2a3f4670e12c?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHJhbmRvbXx8fHx8fHx8fDE3NTM5NDQ1ODh8&ixlib=rb-4.1.0&q=80&w=1080',
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Brake Pad Premium A1',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.0,
                            color: Color(0xFF101518),
                          ),
                        ),
                        Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height:8),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Part No.:',
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF101518),
                                        ),
                                      ),
                                      Text(
                                        'BP-A1-PREM',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF101518),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height:8),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Category:',
                                        style:GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF101518),
                                        ),
                                      ),
                                      Text(
                                        'Brake System',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF101518),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height:8),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Compatible:',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF101518),
                                        ),
                                      ),
                                      Text(
                                        'Toyota Vios, Honda City',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF101518),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height:8),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Vendor:',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF101518),
                                        ),
                                      ),
                                      Text(
                                        'Sakura Parts Sdn Bhd',
                                        style:GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF57636C),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height:8),
                                ],
                              ),
                            ),
                          ),

                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Color(0x00FFB74D),
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.inventory_2,
                                          color: Color(0xFF780c28),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Current Stock:',
                                          style:GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.0,
                                            color: Color(0xFFFF9800),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '15 units',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        color: Color(0xFF101518),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:8),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.store,
                                          color: Color(0xFF57636C),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Min Stock Level:',
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF57636C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '20 units',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        color: Color(0xFF101518),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:8),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.local_shipping,
                                          color: Color(0xFF57636C),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Location:',
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF101518),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'Warehouse 2',
                                      style:GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        color: Color(0xFF101518),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:8),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.warning,
                                          color: Colors.orange,
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Status:',
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF101518),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          8, 4, 8, 4),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Color(0x00FFF3E0),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Color(0x00FF9800),
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Text(
                                            'Low Stock ⚠️',
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.0,
                                              color: Colors.orange,
                                            ),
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
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height:8),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.attach_money,
                                          color: Color(0xFF780C28),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Unit Price:',
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF101518),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'RM 95.00',
                                      style:GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.0,
                                        color: Color(0xFF16857B),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:8),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.receipt,
                                          color: Color(0xFF57636C),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Last Procured:',
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF101518),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '10 July 2025',
                                      style:GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        color: Color(0xFF57636C),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:8),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.schedule,
                                          color: Color(0xFF57636C),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Next Restock ETA:',
                                          style:GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF101518),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '2 Aug 2025',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        color: Color(0xFF57636C),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:8),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.trending_up,
                                          color: Color(0xFF57636C),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Usage Rate:',
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF101518),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '8/month',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        color: Color(0xFF57636C),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:8),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Icon(
                                      Icons.description,
                                      color: Color(0xFF780C28),
                                      size: 20,
                                    ),
                                    SizedBox(width:8),
                                    Text(
                                      'Description:',
                                      style:GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        color: Color(0xFF101518),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:8),
                                Text(
                                  'High-quality brake pad suitable for city driving. Provides excellent stopping power and durability.',
                                  style:GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.0,
                                    color: Color(0xFF57636C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Padding(
                                padding: EdgeInsets.all(24),
                                child:  ElevatedButton(
                                  onPressed: () {
                                    print('Button pressed ...');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    backgroundColor: const Color(0xFF2CA212), // green fill
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(
                                        color: Colors.transparent, // borderSide
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'Restock',
                                    style: GoogleFonts.notoSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                          ],
                        ),
                        SizedBox(height:15),
                      ],
                    ),
                  ),
                  SizedBox(height:16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
